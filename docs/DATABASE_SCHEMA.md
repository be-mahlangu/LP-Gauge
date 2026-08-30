LPG Cylinder Estimation App
MVP Database Schema Specification
Version: 1.0
Database: SQLite
Database Access: Drift
Architecture: Offline-first
Primary Platform: Android
Future Platform: iOS
________________________________________
1. Purpose
This document defines the database structure for the LPG Cylinder Estimation App MVP.
The database is responsible for storing the information required to:
•	Identify the user 
•	Store cylinder information 
•	Store cooking preferences 
•	Store cooking activities 
•	Store estimated cooking times 
•	Track cylinder usage cycles 
•	Support the gas-level calculation 
•	Manage notification thresholds 
•	Support multiple cylinders 
The database will operate locally on the user's device.
No online database is required for the MVP.
________________________________________
2. Database Philosophy
The database should follow four principles:
1. Simple
Only store information the application actually needs.
2. Offline
The application must be fully functional without an internet connection.
3. Reliable
User configuration and cylinder information must survive application restarts.
4. Extendable
The structure should allow future features such as:
•	Marketplace 
•	LPG dealers 
•	Orders 
•	Delivery 
•	User accounts 
•	Cloud synchronisation 
without requiring us to completely rebuild the MVP.
________________________________________
3. High-Level Database Structure
The MVP will use the following core tables:
USER
 │
 ├──── CYLINDER
 │        │
 │        └──── USAGE_CONFIG
 │                  │
 │                  └──── COOKING_ACTIVITY
 │
 └──── NOTIFICATION
A simplified relationship looks like:
USER
 │
 │ 1
 │
 ├───────────────< CYLINDER
 │                     │
 │                     │ 1
 │                     │
 │                     └────────< USAGE_CONFIG
 │                                      │
 │                                      │
 │                                      └────────< COOKING_ACTIVITY
 │
 └───────────────< NOTIFICATION
________________________________________
4. Table Overview
Table	Purpose
users	Stores basic user/profile information
cylinders	Stores each user's LPG cylinders
usage_configs	Stores the usage configuration for a cylinder
cooking_activities	Stores individual cooking activity settings
notifications	Stores generated notification records
________________________________________
5. Users Table
Table Name
users
This table stores the application's local user profile.
Because V1 does not require online authentication, the user does not need an email address or password.
Fields
Field	Type	Required	Description
id	INTEGER	Yes	Internal database identifier
user_id	TEXT	Yes	Human-readable application User ID
created_at	DATETIME	Yes	Date profile was created
updated_at	DATETIME	Yes	Last profile update
Example
id: 1
user_id: LP-000001
created_at: 2026-08-21
updated_at: 2026-08-21
________________________________________
6. User ID
The application will generate an internal User ID.
Example:
LP-000001
The User ID is not an authentication credential.
It simply provides the user with a unique identifier within the application.
For V1, we do not need:
•	Passwords 
•	Email authentication 
•	Phone authentication 
•	Social login 
________________________________________
7. Cylinders Table
Table Name
cylinders
This is one of the most important tables.
It stores the user's LPG cylinders.
This allows the application to eventually support multiple cylinders.
Fields
Field	Type	Required	Description
id	INTEGER	Yes	Unique cylinder record
user_id	INTEGER	Yes	Owner of cylinder
name	TEXT	No	Optional cylinder name
size_kg	REAL	Yes	Cylinder capacity
started_at	DATETIME	Yes	Date/time cylinder was installed
initial_percentage	REAL	Yes	Starting estimated percentage
active	BOOLEAN	Yes	Whether cylinder is currently active
created_at	DATETIME	Yes	Record creation date
updated_at	DATETIME	Yes	Last update
________________________________________
8. Cylinder Sizes
The MVP supports four predefined cylinder sizes:
2 KG
3 KG
5 KG
9 KG
19 KG
The database stores the actual numerical value:
2
3
5
9
19
The UI adds the KG label.
________________________________________
9. Why Store Cylinder Size Instead of Gas Weight?
The application does not need to store the current physical gas weight.
The system calculates the estimated capacity from the cylinder size.
For example:
9 KG × 1,000
=
9,000 grams
Then:
9,000 ÷ 320 g/hour
=
28.125 hours
Therefore:
28.125 × 60
=
1,687.5 estimated minutes
The database only needs to know:
size_kg = 9
The calculation engine handles the rest.
________________________________________
10. Usage Configuration Table
Table Name
usage_configs
This table represents the user's configured cooking routine for a particular cylinder.
It connects the cylinder to its cooking usage settings.
Fields
Field	Type	Required	Description
id	INTEGER	Yes	Configuration ID
cylinder_id	INTEGER	Yes	Associated cylinder
breakfast_enabled	BOOLEAN	Yes	Breakfast selected
lunch_enabled	BOOLEAN	Yes	Lunch selected
dinner_enabled	BOOLEAN	Yes	Dinner selected
supper_enabled	BOOLEAN	Yes	Supper selected
created_at	DATETIME	Yes	Creation date
updated_at	DATETIME	Yes	Last update
________________________________________
11. Cooking Activities Table
Table Name
cooking_activities
This table stores the individual activities selected by the user.
The three predefined activity types are:
Tea/Coffee
Meal
Water
Fields
Field	Type	Required	Description
id	INTEGER	Yes	Activity ID
usage_config_id	INTEGER	Yes	Associated configuration
period	TEXT	Yes	Breakfast/Lunch/Dinner/Supper
activity_type	TEXT	Yes	Tea/Coffee/Meal/Water
quantity	INTEGER	Yes	Number of occurrences
minutes_per_occurrence	REAL	Yes	Estimated minutes per occurrence
created_at	DATETIME	Yes	Creation date
updated_at	DATETIME	Yes	Last update
________________________________________
12. Example Cooking Data
Suppose the user selects:
Breakfast
•	Tea/Coffee × 2 
•	Meal × 1 
•	Water × 1 
And enters:
Tea/Coffee = 5 minutes
Meal = 15 minutes
Water = 10 minutes
The database could contain:
Period	Activity	Quantity	Minutes
Breakfast	Tea/Coffee	2	5
Breakfast	Meal	1	15
Breakfast	Water	1	10
The calculation engine then calculates:
(2 × 5)
+
(1 × 15)
+
(1 × 10)

= 35 minutes
Therefore:
Breakfast = 35 minutes
________________________________________
13. Important Design Decision
The database should not store calculated totals as the primary source of truth.
For example, we don't necessarily need:
breakfast_total = 35
Instead, we store:
Tea/Coffee × 2 × 5
Meal × 1 × 15
Water × 1 × 10
The calculation engine calculates the total when required.
This reduces the risk of stored totals becoming inconsistent with the underlying configuration.
________________________________________
14. Usage Calculation
The application will calculate:
Activity usage =
Quantity × Minutes per occurrence
Then:
Period usage =
Sum of activities within that period
Then:
Daily usage =
Sum of all enabled periods
Example:
Breakfast = 35 minutes
Lunch = 0
Dinner = 0
Supper = 50 minutes

Daily usage = 85 minutes
________________________________________
15. Gas Calculation Constants
The coefficient should not be stored in the user's database.
It is a system-level application constant.
MVP coefficient
320 grams/hour
The calculation engine should define this as a constant.
Conceptually:
GAS_CONSUMPTION_RATE = 320
This means that if the coefficient changes in a future version, the calculation logic can be updated without modifying every user's database.
________________________________________
16. Notification Table
Table Name
notifications
This table stores notification events associated with a cylinder.
Fields
Field	Type	Required	Description
id	INTEGER	Yes	Notification ID
cylinder_id	INTEGER	Yes	Related cylinder
threshold	REAL	Yes	Percentage threshold
notification_type	TEXT	Yes	Warning type
triggered_at	DATETIME	Yes	When notification triggered
acknowledged	BOOLEAN	Yes	Whether user has seen it
________________________________________
17. Notification Thresholds
The MVP has three thresholds:
25%
15%
5%
The database can store the threshold as:
25
15
5
Example:
threshold: 15
notification_type: LOW_GAS
________________________________________
18. Preventing Repeated Notifications
The application must avoid repeatedly notifying the user every time the calculation is refreshed.
For example, once the cylinder crosses:
25%
the application creates a notification.
It should not create another 25% notification every time the dashboard opens.
The notification record provides a way to track this state.
________________________________________
19. Cylinder Lifecycle
A cylinder has a lifecycle.
New Cylinder
     ↓
Active
     ↓
Gas Depleting
     ↓
Low Gas
     ↓
Critical
     ↓
Empty
     ↓
Replaced
The database does not necessarily need to store every one of these as a separate status.
The application can derive most of the state from the calculated percentage.
For example:
> 15% = NORMAL

≤ 15% = WARNING

≤ 5% = CRITICAL

≤ 0% = EMPTY
________________________________________
20. Starting a New Cylinder
When the user receives a refill/new cylinder, the application should allow them to start a new cylinder cycle.
The application can:
1.	Create or reactivate a cylinder. 
2.	Set the cylinder size. 
3.	Record the start date. 
4.	Set estimated capacity to 100%. 
5.	Apply the user's usage configuration. 
6.	Begin the calculation cycle. 
________________________________________
21. Multiple Cylinders
The database is designed to support multiple cylinders.
Example:
User
 │
 ├── Kitchen Cylinder
 │      9 KG
 │
 ├── Heater Cylinder
 │      19 KG
 │
 └── Outdoor Cylinder
        5 KG
Each cylinder has its own:
•	Size 
•	Start date 
•	Usage configuration 
•	Calculated capacity 
•	Notifications 
________________________________________
22. Database Relationships
The primary relationships are:
users
  │
  │ 1-to-many
  ▼
cylinders
  │
  │ 1-to-1
  ▼
usage_configs
  │
  │ 1-to-many
  ▼
cooking_activities
And:
cylinders
  │
  │ 1-to-many
  ▼
notifications
________________________________________
23. Foreign Keys
Foreign-key relationships should be enforced.
For example:
cylinders.user_id
        ↓
users.id
and:
usage_configs.cylinder_id
        ↓
cylinders.id
and:
cooking_activities.usage_config_id
        ↓
usage_configs.id
This prevents orphaned records.
________________________________________
24. Deletion Behaviour
If a cylinder is deleted, its associated configuration and notifications should also be handled appropriately.
The preferred behaviour is:
Delete Cylinder
      ↓
Delete Usage Configuration
      ↓
Delete Cooking Activities
      ↓
Delete Notifications
Alternatively, the application can use soft deletion if future requirements make historical cylinder records important.
For the MVP, keeping the implementation simple is preferred.
________________________________________
25. What the Database Does NOT Store
The MVP database should not store:
•	Actual gas weight 
•	Sensor readings 
•	GPS location 
•	Gas pressure 
•	Stove temperature 
•	Internet usage 
•	Advertising data 
•	Dealer information 
•	Payment information 
•	Marketplace orders 
•	Credit card information 
•	User passwords 
•	Authentication tokens 
These are outside the MVP.
________________________________________
26. Database Schema Summary
┌─────────────────┐
│      USERS      │
├─────────────────┤
│ id              │
│ user_id         │
│ created_at      │
│ updated_at      │
└────────┬────────┘
         │
         │
         ▼
┌─────────────────┐
│    CYLINDERS    │
├─────────────────┤
│ id              │
│ user_id         │
│ name            │
│ size_kg         │
│ started_at      │
│ initial_percent │
│ active          │
│ created_at      │
│ updated_at      │
└──────┬─────┬────┘
       │     │
       │     └─────────────────┐
       │                       │
       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐
│ USAGE_CONFIGS   │    │ NOTIFICATIONS   │
├─────────────────┤    ├─────────────────┤
│ id              │    │ id              │
│ cylinder_id     │    │ cylinder_id     │
│ breakfast       │    │ threshold       │
│ lunch           │    │ type            │
│ dinner          │    │ triggered_at    │
│ supper          │    │ acknowledged    │
│ created_at      │    └─────────────────┘
│ updated_at      │
└────────┬────────┘
         │
         ▼
┌─────────────────────┐
│ COOKING_ACTIVITIES  │
├─────────────────────┤
│ id                  │
│ usage_config_id     │
│ period              │
│ activity_type       │
│ quantity            │
│ minutes_per_occurrence│
│ created_at          │
│ updated_at          │
└─────────────────────┘
________________________________________
27. MVP Database Tables
The final MVP database therefore contains five core tables:
#	Table	Purpose
1	users	User profile
2	cylinders	LPG cylinder records
3	usage_configs	Cooking-period configuration
4	cooking_activities	Cooking activity/time inputs
5	notifications	Threshold notifications
This is deliberately small.
________________________________________
28. Future Database Expansion
The future marketplace could introduce additional tables such as:
dealers
products
dealer_locations
orders
order_items
deliveries
payments
reviews
User accounts/cloud synchronisation could introduce:
accounts
sessions
sync_records
Advertising could introduce appropriate third-party SDK-managed data rather than unnecessarily putting advertising records into our core database.
None of these should be implemented in the MVP.
________________________________________
29. Final Technical Principle
The database should store user configuration and application state, not attempt to become a historical analytics system.
The core logic remains:
USER INPUT
    ↓
DATABASE
    ↓
CALCULATION ENGINE
    ↓
ESTIMATED GAS %
    ↓
DASHBOARD
    ↓
NOTIFICATION
The database's job is simply to remember what the user told the application and what state the application needs to retain.
The calculation engine does the maths.
That separation is important and keeps the MVP technically manageable.

