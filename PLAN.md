# Hortavo — Garden Planning Application

A personal garden planning and plant lifecycle tracking application.

- Simple, mobile-first UI that also works well on desktop
- Single user, no authentication (internal app)
- Location context: Anadia, Portugal — Mediterranean climate, USDA Zone 10a


## Tech Stack

- Rails 8, PostgreSQL, Slim templates
- Turbo (Frames + Streams) + Stimulus for interactivity, no heavy JS frameworks
- Hand-rolled CSS, mobile-first responsive
- RSpec, TDD
- PostgreSQL enums and arrays where applicable
- LLM integration: Gemini 2.5 Pro free tier for auto-populating plant data


## Current Scope

- Plant database (family / species / variety hierarchy) with multi-language names
- Plant lifecycle tracking from seed to harvest, with quantity tracking
- Planting batches for grouping
- Visual reminders/indicators on the dashboard

## Later / Out of Scope

- Garden layout planning / visualization (beds, plots)
- Crop rotation tracking tied to physical locations
- Seed inventory management
- User accounts / authentication
- Push notifications


---


## Database Model

### PlantFamily

Botanical families (e.g. Solanaceae, Brassicaceae). Used for crop rotation rules.

```
plant_families
  id            bigint PK
  description   text
  rotation_notes text
  created_at    timestamp
  updated_at    timestamp
```

### PlantFamilyName

Multiple names per language supported (no uniqueness constraint on language alone).
One name per entity can be marked `primary` for display.

```
plant_family_names
  id              bigint PK
  plant_family_id bigint FK NOT NULL → plant_families
  language        enum(pt, en, hu, la) NOT NULL
  name            varchar NOT NULL
  primary         boolean DEFAULT false
  UNIQUE INDEX on [plant_family_id, language, name]
```

### Plant

Species-level records. Holds the bulk of growing information.

```
plants
  id                      bigint PK
  plant_family_id         bigint FK NOT NULL → plant_families
  description             text (markdown)

  -- Growing requirements
  sun_requirement         enum(full_sun, partial_shade, full_shade)
  water_requirement       enum(low, medium, high)
  soil_ph_min             decimal
  soil_ph_max             decimal
  frost_tolerant          boolean DEFAULT false
  min_temperature         integer (°C)
  max_temperature         integer (°C)
  spacing_cm              integer
  row_spacing_cm          integer

  -- Sowing / pre-treatment
  sowing_depth_cm         decimal
  needs_light_to_germinate boolean DEFAULT false
  needs_soaking           boolean DEFAULT false
  soaking_hours           integer
  needs_scarification     boolean DEFAULT false
  scarification_notes     text
  needs_stratification    boolean DEFAULT false
  stratification_days     integer
  direct_sow              boolean DEFAULT true
  indoor_start            boolean DEFAULT true
  germination_temp_min    integer (°C)
  germination_temp_max    integer (°C)

  -- Calendar (PostgreSQL integer[], GIN indexed)
  indoor_sow_months       integer[]
  outdoor_sow_months      integer[]
  transplant_months       integer[]
  harvest_months          integer[]

  -- Typical timings
  days_to_germination_min integer
  days_to_germination_max integer
  days_to_transplant      integer (from sowing)
  days_to_maturity        integer (from transplant or direct sow)

  created_at              timestamp
  updated_at              timestamp
```

### PlantName

```
plant_names
  id        bigint PK
  plant_id  bigint FK NOT NULL → plants
  language  enum(pt, en, hu, la) NOT NULL
  name      varchar NOT NULL
  primary   boolean DEFAULT false
  UNIQUE INDEX on [plant_id, language, name]
```

### Variety

Cultivar-level records. Most fields are nullable overrides — when null, the value
is inherited from the parent Plant via `effective_*` methods.

```
varieties
  id                      bigint PK
  plant_id                bigint FK NOT NULL → plants
  description             text

  -- Overrides (all nullable, inherit from Plant when null)
  days_to_germination_min integer
  days_to_germination_max integer
  days_to_maturity        integer
  spacing_cm              integer
  row_spacing_cm          integer

  created_at              timestamp
  updated_at              timestamp
```

### VarietyName

```
variety_names
  id          bigint PK
  variety_id  bigint FK NOT NULL → varieties
  language    enum(pt, en, hu, la) NOT NULL
  name        varchar NOT NULL
  primary     boolean DEFAULT false
  UNIQUE INDEX on [variety_id, language, name]
```

### Tags

Simple tagging system for plants (greens, beans, fruit, herb, root, legume, etc.).

```
tags
  id    bigint PK
  name  varchar NOT NULL UNIQUE

plant_tags
  plant_id  bigint FK NOT NULL → plants
  tag_id    bigint FK NOT NULL → tags
  UNIQUE INDEX on [plant_id, tag_id]
```

### Plant Relationships

#### Companion Planting

Which plants grow well (or poorly) together.

```
companion_plantings
  id                  bigint PK
  plant_id            bigint FK NOT NULL → plants
  companion_plant_id  bigint FK NOT NULL → plants
  relationship        enum(good, bad) NOT NULL
  notes               text
  UNIQUE INDEX on [plant_id, companion_plant_id]
```

#### Succession Planting

What can follow what in the same bed across a season.

```
succession_plantings
  id                    bigint PK
  predecessor_plant_id  bigint FK NOT NULL → plants
  successor_plant_id    bigint FK NOT NULL → plants
  notes                 text
  UNIQUE INDEX on [predecessor_plant_id, successor_plant_id]
```

Crop rotation is derived from PlantFamily — the `rotation_notes` field plus family
membership provides the "don't repeat the same family in the same spot" logic.


### Planting Tracker

#### PlantingBatch

Groups of plantings started together. Every planting belongs to a batch.

```
planting_batches
  id          bigint PK
  name        varchar NOT NULL
  date        date (null while planning)
  status      enum(planning, active, completed) NOT NULL DEFAULT planning
  notes       text
  created_at  timestamp
  updated_at  timestamp
```

Lifecycle:
- `planning` — assembling what to sow. Dashboard shows pre-treatment requirements
  and lead times for the selected varieties.
- `active` — sowing has started. Transitions when first planting is sowed.
- `completed` — all plantings in batch are inactive. Automatic transition.

#### Planting

One specific variety being grown, tracked through its lifecycle.

```
plantings
  id                bigint PK
  variety_id        bigint FK NOT NULL → varieties
  planting_batch_id bigint FK NOT NULL → planting_batches
  sow_date          date (null while batch is planning)
  method            enum(indoor, direct_outdoor) NOT NULL
  quantity_sown     integer NOT NULL
  current_quantity  integer NOT NULL (cached, updated on events)
  current_status    enum(...lifecycle statuses) NOT NULL (cached, see lifecycle)
  notes             text
  active            boolean DEFAULT true
  created_at        timestamp
  updated_at        timestamp
```

#### PlantingEvent

Timestamped lifecycle events. The core tracking mechanism.

```
planting_events
  id              bigint PK
  planting_id     bigint FK NOT NULL → plantings
  event_type      enum(...event types) NOT NULL
  event_date      date NOT NULL
  quantity        integer
  harvest_amount  decimal (for harvest_logged only)
  harvest_unit    enum(kg, units, bunches) (for harvest_logged only)
  notes           text
  created_at      timestamp
  updated_at      timestamp
```


---


## Lifecycle Design

### Event Types (in progression order)

```
planned → pre_treatment → sowed → germinated → potted_up →
hardening_off → transplanted → established → harvesting →
dormant → finished / failed
```

Additional non-status events: `harvest_logged`, `note`

Not all stages apply to all plants. Common paths:

```
Direct outdoor sow:
  planned → sowed → germinated → established → harvesting → finished

Indoor start:
  planned → sowed → germinated → potted_up → hardening_off →
  transplanted → established → harvesting → finished

With pre-treatment:
  planned → pre_treatment → sowed → germinated → ...

Quick failure:
  planned → sowed → failed

Perennial / overwintering:
  ... → harvesting → dormant → established → harvesting → dormant → ...
```

### Status Derivation

`current_status` = the highest-ranked event type among all events for this planting,
**excluding** `note`, `harvest_logged`, `failed`, and `finished`.

Exception: if `current_quantity` has reached 0, then `current_status` = `finished`
(if any finished events exist) or `failed` (if only failed events reduced it to 0).

### Quantity Tracking

Each event records a **delta** — "this happened to N plants."

| Event type       | Quantity meaning           | Effect on current_quantity      |
|------------------|----------------------------|---------------------------------|
| `planned`        | How many planned           | Sets initial current_quantity   |
| `sowed`          | How many sown              | Resets current_quantity          |
| `germinated`     | How many germinated        | No change                       |
| `potted_up`      | How many potted up         | No change                       |
| `hardening_off`  | How many started hardening | No change                       |
| `transplanted`   | How many transplanted      | No change                       |
| `established`    | How many established       | No change                       |
| `harvesting`     | How many producing         | No change                       |
| `dormant`        | How many overwintering     | No change                       |
| `failed`         | **How many died**          | **current_quantity -= quantity** |
| `finished`       | **How many done/cleared**  | **current_quantity -= quantity** |
| `harvest_logged` | — (uses harvest_amount)    | No change                       |
| `note`           | —                          | No change                       |

Progression events are informational — they record how many plants reached that stage.
Multiple events of the same type are valid (e.g. `germinated 6` then `germinated 3`
days later = 9 total germinated).

When `current_quantity` reaches 0, `active` is set to false.

When failures occur, which stage the plants were at is captured in notes — the system
does not track per-stage population counts (acceptable trade-off for simplicity).


---


## UI Structure

### Navigation

Four main sections. Mobile: bottom nav. Desktop: sidebar or top nav.

1. **Dashboard** (home)
2. **Plantings** (lifecycle tracking)
3. **Plants** (database / encyclopedia)
4. **Calendar** (month view)

### Dashboard

- **Reminders panel** — visual indicators (flash-style), not push notifications:
  - Seedlings ready to harden off (based on days_to_transplant elapsed)
  - What to sow this month (based on calendar data)
  - Stale plantings (no event logged in N days)
  - Pre-treatment reminders for planned batches
- **Active plantings summary** — counts by status
- **Quick action** — "New batch" / "Log event" buttons

### Plantings Section

- **List view**: grouped by batch, filterable by status, searchable by plant/variety name
  - Each row: variety name, status badge, quantity, days since last event
  - Batch header shows batch status and date
- **Detail view** (Turbo Frame):
  - Timeline of events (vertical, most recent first)
  - Current status + quantity prominently displayed
  - Context-sensitive action buttons (e.g. if `germinated`, show "Pot Up", "Transplant", "Failed")
  - Link to variety/plant database entry
  - Harvest log sub-section with optional amounts
- **New planting flow**:
  - Create or select a batch
  - Search/pick variety (autocomplete across all languages)
  - If variety doesn't exist → trigger LLM-assisted creation flow
  - Enter quantity, method, date
  - Creates Planting + initial `planned` or `sowed` event

### Plants Database Section

- **Browse/search**: text search across all name languages (ILIKE on name tables),
  filter by tag, filter by family, filter by "what to sow in month X"
- **Plant detail page**:
  - Structured info in collapsible sections (requirements, sowing, calendar, etc.)
  - Calendar visualization (12-month bar with colored segments)
  - Pre-treatment requirements highlighted
  - Companion planting list (good/bad)
  - Succession planting suggestions
  - Crop rotation info (via family)
  - Overwintering notes (in description)
  - **Our history**: past plantings with outcomes, germination rates, survival rates
  - Varieties list with override details
- **Add/Edit**:
  - LLM-assisted: enter name + variety → Gemini populates all fields as draft → review → save
  - Manual fallback for full control or when LLM is unavailable
  - Creating a variety auto-creates the Plant and PlantFamily if they don't exist

### Calendar Section

- **Month view**: what to sow (indoor/outdoor), transplant, harvest for each month
- Cross-referenced with active plantings (highlight things you're already growing)
- Click plant name → plant detail page


---


## LLM Integration

Used **only** when adding new plants/varieties to the database.

### Flow

1. User enters plant name + variety name (any language)
2. Backend sends structured prompt to Gemini 2.5 Pro with:
   - The name/variety
   - Location context: "Anadia, Portugal, Mediterranean climate, USDA Zone 10a"
   - Exact JSON schema matching our model fields
   - Instruction to return error if variety doesn't exist or input is invalid
3. Response parsed into draft form fields
4. User reviews, edits if needed, saves

### Design Considerations

- **Structured output**: request JSON with field names matching our models
- **Validation**: sanity-check ranges (pH 0-14, temperatures -50 to 60, months 1-12, etc.)
- **Caching**: once a variety is in the DB, never re-query the LLM for it
- **Rate limiting**: respect Gemini free tier limits, queue if needed
- **Graceful degradation**: if Gemini is down or rate-limited, fall back to manual entry
- **Prompt context**: include overwintering tips, companion planting, pre-treatment
  requirements in the prompt so we get comprehensive data


---


## Key Implementation Patterns

### Variety Inheritance

Varieties delegate to their parent Plant for any field that is null:

```ruby
class Variety
  def effective_days_to_maturity
    days_to_maturity || plant.days_to_maturity
  end
  # Same pattern for all overridable fields
end
```

### Event-Driven Status Updates

After a PlantingEvent is created:

1. Recalculate `current_status` (highest progression event)
2. Adjust `current_quantity` if event is `failed` or `finished`
3. Set `active = false` if `current_quantity == 0`
4. Check if batch should transition to `completed`

### Multi-Language Search

```sql
SELECT plants.* FROM plants
JOIN plant_names ON plant_names.plant_id = plants.id
WHERE plant_names.name ILIKE '%search_term%'
```

Search also spans variety_names and plant_family_names for comprehensive results.

### Calendar Queries

```sql
-- What to sow indoors in February:
SELECT * FROM plants WHERE indoor_sow_months @> ARRAY[2]
```
