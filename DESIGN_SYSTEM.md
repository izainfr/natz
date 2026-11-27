# ATZ ELECTRONICS V3.1 — Workshop Instrument UI

## Design direction

- **Product:** Repair-service operations for an electronics workshop.
- **Character:** Precise, dependable, hands-on.
- **World:** A professional service counter and technician workbench: graphite equipment, inspection labels, stainless surfaces and printed service receipts.
- **Moments:** The repair queue with elapsed device age; the customer repair ticket and printable receipt.
- **Signature:** The ATZ service ticket number paired with elapsed days, used as a consistent operational reference.

## Unslop design system

This interface redesign adapts the Unslop methodology by **Damir Sokolovsky**, licensed under **CC BY 4.0**. Attribution is retained here and in the application stylesheet.

### Nine passes

1. **Spacing:** Consolidated around a 4px rhythm; consistent navigation, card and form spacing.
2. **Colour:** Quiet neutral surfaces, graphite navigation, one restrained instrument-blue action colour, and semantic status colours.
3. **Icons:** Replaced navigation glyphs with a consistent inline SVG line-icon treatment.
4. **Copy:** Removed the generic greeting headline and replaced it with repair-operations language.
5. **Typography:** System sans-serif stack, restrained weights, tabular numerals for operational figures, sentence-case labels.
6. **Layout:** Preserved all eight sections; improved dashboard hierarchy, responsive breakpoints and mobile navigation.
7. **Details:** Refined inputs, buttons, status labels, focus states, table headers, modal surfaces and print styling.
8. **Visuals:** Removed decorative gradients and icon bubbles; the repair data and receipt remain the visual focus.
9. **Motion:** Short, restrained interaction transitions and reduced-motion support.

## Functionality preservation

The existing DOM IDs and application logic were retained. The only JavaScript addition is mobile navigation open/close behavior and its scrim. Existing login, roles, customers, jobs, ticket IDs, job status updates, payment and reversal routes, receipts, WhatsApp message preparation, inventory, expenses, staff, audit, settings and age filters remain wired to the same elements and API endpoints.

No API contract, database migration or business rule was changed in this visual redesign.

## Validation performed

- All 63 original HTML element IDs are retained.
- All eight navigation sections and eight page sections are present.
- Existing form IDs and key interaction hooks are retained.
- Inline JavaScript passes `node --check`.
- Stylesheet parses with zero top-level CSS parse errors.
- Desktop static preview rendered and visually inspected at 1440px width.
- Mobile responsive rules reviewed and a narrow-screen composition preview generated at 390px.
- Actual browser-based interaction and device testing could not be completed in this environment because the available headless browser was blocked by the execution environment. Validate the deployed build on a real desktop browser and iOS/Android before production use.

## Notes

This is a visual/UI update only. It does not make the application production-certified or resolve pre-existing backend, hosting, security, operational or accounting limitations. The Cloudflare deployment must still be tested separately.


## LED / Smart TV-only product specialization

Business scope confirmed: **LED and Smart TVs only**. The interface now uses television-specific language and repair workflows rather than a generic electronics or multi-device service model.

### Product vocabulary and navigation
- Dashboard: TV service overview, active TV repairs, TV repair tickets, time in workshop, TV components.
- New intake: TV brand, model number and serial number, TV service type, reported TV fault, screen and cabinet condition, accessories received.
- Service types: LED TV, Smart LED TV, QLED, OLED, panel/display diagnosis, mainboard, power supply, T-Con, backlight, firmware/software, TV installation/setup.
- Inventory: TV component names and examples including backlight strips, power-supply boards, mainboards, T-Con boards and remotes.
- Customer communication and receipts identify the unit as a television.

### TV fault intake assistance
Quick-add symptom tags were added to the existing customer complaint field: no power, standby-only, sound/no picture, no backlight, screen lines, flicker/dim image, restart/boot loop, HDMI/input and Smart TV/Wi-Fi. Tags append to the existing complaint text and therefore use the existing persistence path; no new non-persistent diagnostic fields were introduced.

### Preserved data and business logic
- The original eight application sections and their DOM IDs are retained.
- The repair status enum and transition graph are unchanged (including the internal status value `Waiting for Parts`).
- Existing API endpoints, request payload fields, authentication, roles, ticket numbering, payments, reversals, WhatsApp preparation, receipt printing, audit, date-age filters and configurable uncollected-device policy are unchanged.
- No SQL migration or Worker API modification was required. TV service type is stored in the existing `service_category` field.

### Scope boundaries
This build is specialized for LED / Smart TV repair. It intentionally removes Home Appliance and Other Electronics choices from new-job intake. It does not yet add dedicated persisted fields for voltage measurements, panel code, backlight strip code, firmware version, detailed technician diagnosis, QC readings or warranty terms. Those require a separately designed database/API enhancement and should not be represented as saved fields until implemented and tested.

### Attribution
This specialization continues the Unslop methodology by **Damir Sokolovsky**, licensed **CC BY 4.0**.
