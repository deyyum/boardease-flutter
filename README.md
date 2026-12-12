# BoardEase: Boarding House Rent & Tenant Manager

**BoardEase** is an offline-first Flutter mobile application designed for boarding house owners and caretakers to manage room occupancy, track tenant profiles, and monitor monthly rent collections with 6-month visual analytics.

## Features
- **Overview Dashboard:** Tracks monthly rent collected vs. target goal, active boarders, and vacant bed slots.
- **Tenant Management (CRUD):** Add, view, update, and delete boarder records with room categories (`Solo Room`, `Twin Sharing`, `Bedspace`), due dates, and contact details.
- **Search & Status Filtering:** Instant search by name or room number and one-tap filters (`All`, `Paid`, `Unpaid`, `Overdue`).
- **Rent Payment Tracking:** Record monthly rent payments and view payment history per tenant.
- **6-Month Analytics:** Visual rent collection insights powered by `fl_chart`.
- **Offline Storage:** Automatically saves all tenant, payment, and property settings locally using `shared_preferences`.

## How to Run
1. Clone this repository:
   ```bash
   git clone [https://github.com/deyyum/boardease-flutter.git](https://github.com/deyyum/boardease-flutter.git)
   cd boardease-flutter