Product Requirements Document (PRD)
LPG Cylinder Usage Estimation & Monitoring App
MVP Version 1.0
________________________________________
1. Product Overview
The LPG Cylinder Usage Estimation App is a mobile application designed to help households estimate the remaining capacity of an LPG gas cylinder based on their normal cooking and gas usage patterns.
The application does not physically measure LPG and does not require sensors, connected cylinders, IoT hardware, or internet connectivity for its core functionality.
Instead, the application uses:
•	User-selected cooking periods
•	User-selected cooking activities
•	User-provided cooking-time estimates
•	LPG cylinder size
•	A fixed LPG consumption coefficient
The application converts the cylinder’s LPG capacity into an estimated number of available stove-usage minutes. It then subtracts the user’s estimated usage from this allowance and displays the estimated remaining capacity as a percentage through a visual gas-cylinder gauge.
Core Product Principle
Turn an LPG cylinder into a simple digital fuel gauge based on estimated household usage.
The product should prioritize simplicity, accessibility and ease of use over technical complexity.
________________________________________
2. Problem Statement
Many households using LPG cylinders do not have a simple way to estimate how much gas remains in their cylinder or when they are likely to need a replacement.
This can result in cylinders unexpectedly running out during cooking, particularly in households that do not track their gas consumption.
Existing solutions may involve physically weighing cylinders, installing sensors, or using smart LPG hardware. These approaches introduce additional equipment, cost and technical complexity.
The MVP will address the problem through a simple software-based estimation system that allows users to configure their normal gas usage and view an estimated remaining cylinder capacity directly from their mobile phone.
________________________________________
3. Product Goal
The primary goal of the MVP is to provide users with a simple visual indication of their estimated LPG cylinder capacity and warn them before the cylinder reaches critically low levels.
The application should allow a non-technical user to:
1.	Configure their LPG cylinder.
2.	Define their normal cooking periods.
3.	Define the cooking activities they perform.
4.	Enter estimated cooking times.
5.	Automatically calculate estimated LPG usage.
6.	View the estimated remaining LPG percentage.
7.	Receive warnings as the estimated capacity decreases.
________________________________________
4. MVP Scope
Included in MVP
•	LPG cylinder size selection
•	Cooking-period selection
•	Cooking-item selection
•	Cooking-time estimation
•	Automatic usage calculation
•	LPG capacity estimation
•	Visual cylinder gauge
•	Remaining percentage display
•	Low-level alerts
•	User profile
•	Internal User ID
•	Multiple-cylinder support
•	Offline functionality
•	Basic notification system
•	Google Play Store-ready Android application
•	Architecture that can accommodate future advertising
•	Architecture that can accommodate a future LPG marketplace
Excluded from MVP
The following will not be implemented in Version 1:
•	Physical LPG sensors
•	Smart weighing scales
•	IoT hardware
•	Bluetooth cylinder monitoring
•	Wi-Fi-connected cylinders
•	Automatic physical gas measurement
•	Machine learning
•	AI-based predictions
•	Complex statistical modelling
•	Real-time physical LPG measurements
•	LPG supplier marketplace transactions
•	Online cylinder ordering
•	Payment processing
•	iOS application
These may be considered for future versions.
________________________________________
5. Target User
The primary target user is a household LPG user who wants a simple way to estimate when their cylinder is running low.
The interface must particularly accommodate users who:
•	Are not technically fluent
•	May be unfamiliar with complex mobile applications
•	Prefer simple visual information
•	Do not want to manually perform calculations
•	May primarily use Android smartphones
The application should be usable by a person approximately 50 years old with limited technical confidence.
________________________________________
6. User Flow
Stage 1: Open Application
The user opens the application.
If this is the user’s first time using the application, they are taken through the initial setup process.
________________________________________
Stage 2: Select Cylinder Size
The user selects the size of the LPG cylinder they are using.
Available options:
•	2 kg
•	3 kg
•	5 kg
•	9 kg
•	14 kg
•	19 kg
Example:
Select your cylinder size
○ 2 KG
○ 5 KG
● 9 KG
○ 19 KG
The selected cylinder size becomes the basis for the cylinder-capacity calculation.
________________________________________
7. Cooking Period Selection
The user selects the periods during which they normally use their gas stove.
Available options:
•	Breakfast
•	Lunch
•	Dinner
•	Supper
The user may select one or multiple periods.
Example:
When do you normally use your gas stove?
☑ Breakfast
☐ Lunch
☐ Dinner
☑ Supper
Only selected periods continue to the next configuration stage.
________________________________________
8. Cooking Activity Selection
For every selected cooking period, the user selects the activities relevant to that period.
Available cooking items:
Tea/Coffee
Used for boiling water for tea or coffee.
The user can specify the number of times this activity normally occurs.
Example:
Tea/Coffee × 2
This means the estimated boiling duration will be applied twice.
Meal
“Meal” is an umbrella category representing cooking activities that occur during that particular period.
It may include:
•	Oats
•	Porridge
•	Maize meal/pap
•	Eggs
•	Vegetables
•	Meat
•	Other meals
Users do not need to separately enter every meal component.
Instead, the user combines their estimated cooking time and enters it as one value under Meal.
Water
Represents water heating for any purpose, including:
•	Cooking
•	Bathing
•	Cleaning
•	Other household purposes
The user enters their normal estimated heating time as a single value.
________________________________________
9. Cooking-Time Input
After selecting their cooking activities, the user enters the estimated duration for each activity in minutes.
Example:
Breakfast
Tea/Coffee = 5 minutes
Meal = 15 minutes
Water = 10 minutes
The application calculates:
Breakfast = 30 minutes
If Tea/Coffee was selected twice:
Tea/Coffee = 5 × 2 = 10 minutes
The calculation would therefore become:
10 + 15 + 10 = 35 minutes
The same process occurs for every selected cooking period.
________________________________________
10. Daily Usage Calculation
The application combines the estimated usage of all selected cooking periods.
Example:
Cooking Period	Estimated Usage
Breakfast	35 minutes
Lunch	0 minutes
Dinner	0 minutes
Supper	50 minutes
Total	85 minutes/day
The application stores:
Estimated daily stove usage = 85 minutes
This value becomes the basis for the cylinder depletion calculation.
________________________________________
11. LPG Consumption Model
The MVP will use one fixed LPG consumption coefficient.
V1 Coefficient
300 grams of LPG per hour
No other consumption coefficients will be considered in V1.
The application assumes this coefficient regardless of:
•	Burner size
•	Flame intensity
•	Cooking method
•	Appliance differences
This is an intentional simplification for the MVP.
________________________________________
12. Cylinder-to-Minutes Conversion
The application converts the selected cylinder capacity into estimated available stove-usage minutes.
Formula
Cylinder minutes = Cylinder weight in grams ÷ 300 g/hour × 60
Example: 9 kg cylinder
9 kg = 9,000 grams
9,000 ÷ 300 = 30 hours
30 × 60 = 1,800 minutes
Therefore:
9 kg cylinder = 1,800 estimated usage minutes
Example: 19 kg cylinder
19 kg = 19,000 grams
19,000 ÷ 300 = 63 hours
63 × 60 = 3,780 minutes
Therefore:
19 kg cylinder = 3,780 estimated usage minutes
The same calculation applies to all supported cylinder sizes.
________________________________________
13. Estimated Remaining Capacity
The application uses the user’s estimated daily usage to determine the estimated remaining cylinder capacity.
Basic calculation
Remaining minutes = Total cylinder minutes − Estimated consumed minutes
The percentage is calculated as:
Remaining % = Remaining minutes ÷ Total cylinder minutes × 100
Example:
9 kg cylinder:
Total available = 1,800 minutes
User’s estimated daily usage:
100 minutes
After one day:
1,800 − 100 = 1,700 minutes
1,700 ÷ 1,800 × 100
= 94.4% remaining
The dashboard therefore displays approximately:
94%
________________________________________
14. Estimated Cylinder Lifespan
The application may also calculate the estimated number of days the cylinder can last based on the user’s declared daily usage.
Formula
Estimated days = Total cylinder minutes ÷ Estimated daily usage minutes
Example:
1,800 ÷ 100
= 18 estimated days
This figure should be displayed as an estimate rather than a guarantee.
Example:
Estimated time remaining: 18 days
________________________________________
15. Dashboard
The dashboard is the primary screen of the application.
The main focus should be the user’s current estimated gas level.
Primary dashboard elements
1.	Gas cylinder graphic
2.	Visual liquid/fill level
3.	Remaining percentage
4.	Estimated time remaining
5.	Current cylinder information
6.	Navigation menu
Example conceptual layout:
Estimated Gas Remaining
73%
[ Gas Cylinder Graphic ]
Approximately 13 days remaining
________________________________________
16. Gas Cylinder Visualisation
The gas cylinder will be represented using a graphical illustration.
The cylinder itself should use the application’s primary visual styling, while the estimated LPG capacity will be represented as a liquid/fill element.
Normal state
•	Cylinder: Blue/Navy
•	Liquid: Gold/Yellow
The liquid level should visually decrease as estimated capacity decreases.
The visual behaviour should resemble the depletion animation of a smartphone battery.
The percentage number should appear prominently above or near the cylinder.
________________________________________
17. Low-Gas Visual States
The cylinder illustration should change visual emphasis as the estimated capacity decreases.
Above 15%
Normal state:
•	Blue/Navy cylinder
•	Gold/Yellow liquid
At 15% or below
Caution state:
•	Cylinder remains visually recognisable
•	Liquid/indicator changes to cautionary orange
•	Warning messaging becomes more prominent
At 5% or below
Critical state:
•	Indicator changes to blood red
•	Strong warning message displayed
•	User is informed that the cylinder is critically low
The visual transition should be simple and immediately understandable.
________________________________________
18. Notifications
The MVP will contain three primary low-capacity notifications.
Alert 1: 25%
The user receives a popup notification when estimated capacity reaches:
25%
Example:
Gas is running low
Your cylinder is estimated to have 25% capacity remaining.
Alert 2: 15%
The user receives a second warning:
Gas level is low
Your cylinder is estimated to have 15% capacity remaining.
The cylinder visualisation changes to the cautionary orange state.
Alert 3: 5%
The user receives a critical warning:
Gas critically low
Your cylinder is estimated to have 5% capacity remaining.
The cylinder visualisation changes to the critical red state.
Notification Requirement
Each threshold should trigger once per cylinder depletion cycle rather than repeatedly notifying the user every time the application recalculates.
________________________________________
19. Multiple Cylinder Support
The application should support multiple cylinders.
This is necessary for users who may use different cylinders for different purposes, such as:
•	Cooking
•	Heating
•	Other household applications
Users should be able to create and manage multiple cylinder profiles.
Each cylinder should maintain its own:
•	Cylinder size
•	Usage configuration
•	Estimated capacity
•	Usage state
•	Notification thresholds
The dashboard should allow the user to identify which cylinder they are currently viewing.
________________________________________
20. Navigation
The primary navigation should contain:
Home
Displays the active cylinder’s estimated gas level.
Notifications
Displays relevant alerts and notification history.
Cylinders
Allows users to:
•	View cylinders
•	Add cylinders
•	Select an active cylinder
•	Configure cylinder information
Profile
Contains user information and application-related settings.
Marketplace
A marketplace icon should be included in the interface architecture for future expansion.
The marketplace will eventually connect LPG users with LPG cylinder dealers.
Marketplace functionality is outside MVP scope.
________________________________________
21. User Profile
Each user will have an internal User ID.
The application should generate the User ID automatically.
Users should not be required to manually create or remember the ID.
The profile should remain simple and should not require unnecessary personal information for MVP functionality.
________________________________________
22. UI/UX Requirements
The interface must be:
•	Clean
•	Modern
•	Professional
•	Minimalist
•	Simple
•	Mobile-first
•	Easy to understand
•	Accessible to users with limited technical confidence
The application should avoid:
•	Clutter
•	Excessive information
•	Deep navigation structures
•	Complicated settings
•	Unnecessary animations
•	Technical terminology
The user should be able to understand their gas status almost immediately after opening the dashboard.
________________________________________
23. Visual Design System
Primary Colours
Purpose	Colour	Hex
Primary Navy	Main actions/headings	#0B2347
Accent Gold/Yellow	LPG liquid/normal capacity	#EEC033
Body Text / Slate	Main text	#3D485E
White	Main background	#FFFFFF
Soft Grey	Secondary surfaces	#F4F5F7
Border Grey	Borders/dividers	#D9DDE3
Muted Text	Secondary information	#7B8493
Warning colours should be introduced for depletion states:
•	Orange for 15%
•	Blood red for 5%
________________________________________
24. Typography
Use a clean professional sans-serif typeface such as:
•	Inter
•	Aptos
•	Or a comparable modern sans-serif font
Typography hierarchy:
Page headings
Strong navy and prominent.
Section headings
Medium weight.
Body text
Compact and highly readable.
Metadata
Small and muted.
The interface should maintain a strong visual hierarchy without excessive font sizes.
________________________________________
25. UI Components
Interface components should use:
•	Compact controls
•	Thin borders
•	Subtle rounded corners
•	Minimal shadows
•	Strong navy primary actions
•	Clear selection states
•	Large enough touch targets for comfortable mobile interaction
Dropdowns and selection controls should be straightforward.
Where appropriate, selected cooking items should use clear checkmarks.
________________________________________
26. Icons
Icons should be:
•	Small
•	Simple
•	Line-based
•	Consistent in stroke weight
Preferred colours:
•	Navy
•	Slate
•	Grey
Large decorative icons should be avoided.
Icons should support understanding rather than dominate the interface.
________________________________________
27. Offline Functionality
The application must function without an internet connection for its core functionality.
Offline functionality must include:
•	User profile
•	Cylinder information
•	Cooking configuration
•	Usage calculations
•	Dashboard
•	Gas percentage calculation
•	Visual cylinder gauge
•	Local notifications
The core calculation engine must execute locally on the device.
An internet connection should not be required to calculate or display the estimated gas level.
________________________________________
28. Data Storage
MVP user configuration and calculation data should be stored locally on the device.
The application should maintain data necessary to calculate:
•	User ID
•	Cylinder profiles
•	Cylinder size
•	Selected cooking periods
•	Selected cooking activities
•	Activity quantities
•	Estimated activity duration
•	Estimated daily usage
•	Current estimated remaining capacity
•	Notification status
The data model should be designed so that cloud synchronisation can be introduced in a future version without requiring a complete application rewrite.
________________________________________
29. Security Requirements
The application must be developed according to Google Play Store security and application requirements.
Security considerations should include:
•	Secure local data storage where appropriate
•	No unnecessary collection of personal information
•	Safe handling of User IDs
•	Secure application permissions
•	No hard-coded sensitive credentials
•	Secure notification handling
•	Secure future API architecture
The MVP should follow the principle of collecting only the information necessary for the application to operate.
________________________________________
30. Advertising Considerations
The MVP will not necessarily display advertisements at launch, but the application architecture must accommodate future advertising integration.
Advertising implementation should not:
•	Interfere with the gas gauge
•	Obstruct important alerts
•	Make the application difficult to use
•	Appear during critical warning notifications
•	Create accidental clicks
The architecture should allow an advertising SDK to be integrated later without requiring major restructuring of the application.
________________________________________
31. Future Marketplace
A future version may introduce an LPG marketplace.
The marketplace could eventually allow:
•	LPG dealers to register
•	Users to discover nearby LPG suppliers
•	Cylinder prices to be displayed
•	Users to contact or order from suppliers
•	Delivery options
•	Purchase confirmation
•	Delivery notifications
The marketplace is not part of MVP functionality.
However, the application architecture should avoid decisions that would prevent future integration with:
•	Backend APIs
•	User accounts
•	Dealer accounts
•	Online services
•	Payments
•	Location services
•	Notifications
The marketplace should therefore be treated as a future module rather than embedded directly into the MVP calculation engine.
________________________________________
32. Future iOS Version
The MVP will initially target Android and Google Play Store distribution.
The application should be developed using a technology stack capable of supporting a future iOS version with reasonable code reuse where practical.
The architecture should separate:
•	UI
•	Calculation logic
•	Data storage
•	Notifications
•	External services
This separation will make future platform expansion easier.
________________________________________
33. GitHub Documentation Requirements
The entire development process must be documented through GitHub.
The repository should contain:
•	README
•	Project overview
•	Product requirements
•	Technical architecture
•	Data model
•	Calculation formulas
•	UI/UX documentation
•	Development setup instructions
•	Environment configuration instructions
•	Version history
•	Known issues
•	Future roadmap
Development should use version control from the beginning.
Major feature development should be separated into logical commits or branches where appropriate.
________________________________________
34. MVP Functional Requirements
ID	Requirement	Priority
FR-001	User can select cylinder size	Must Have
FR-002	User can select cooking periods	Must Have
FR-003	User can select cooking activities	Must Have
FR-004	User can specify Tea/Coffee quantity	Must Have
FR-005	User can enter cooking duration	Must Have
FR-006	System calculates daily estimated usage	Must Have
FR-007	System converts cylinder size into estimated usage minutes	Must Have
FR-008	System calculates remaining estimated capacity	Must Have
FR-009	Dashboard displays remaining percentage	Must Have
FR-010	Dashboard displays visual cylinder gauge	Must Have
FR-011	System generates 25% notification	Must Have
FR-012	System generates 15% notification	Must Have
FR-013	System generates 5% notification	Must Have
FR-014	Cylinder visual changes at warning thresholds	Must Have
FR-015	User can create/manage multiple cylinders	Must Have
FR-016	User has an automatically generated User ID	Must Have
FR-017	Application operates offline	Must Have
FR-018	Application provides notification history	Should Have
FR-019	Application architecture supports future advertising	Should Have
FR-020	Application architecture supports future marketplace	Should Have
________________________________________
35. Non-Functional Requirements
Performance
The application should:
•	Open quickly
•	Perform calculations immediately
•	Maintain smooth navigation
•	Avoid unnecessary network requests
Reliability
Core calculations must work without internet connectivity.
Usability
A first-time user should be able to configure their cylinder without technical assistance.
Maintainability
Calculation logic must be separated from presentation/UI code.
Scalability
The architecture should allow future integration of:
•	Cloud services
•	Marketplace functionality
•	Advertising
•	User accounts
•	Dealer accounts
•	iOS
•	Additional cylinder types
________________________________________
36. Core Calculation Engine
The calculation engine should remain intentionally simple.
Fixed coefficient
300 g/hour
Cylinder capacity
Cylinder Weight (kg) × 1,000 = Cylinder Weight (g)
Available usage hours
Cylinder Weight (g) ÷ 300
Available usage minutes
Available Hours × 60
Daily usage
Sum of all selected activity durations × activity quantity
Estimated consumed minutes
Daily Usage × Estimated Days Elapsed
Remaining minutes
Total Cylinder Minutes − Estimated Consumed Minutes
Remaining percentage
Remaining Minutes ÷ Total Cylinder Minutes × 100
The final percentage should be constrained between:
0% and 100%
The application should never display a negative gas percentage.
________________________________________
37. Example Calculation
User configuration
Cylinder:
9 kg
Breakfast:
•	Tea/Coffee × 2 = 10 minutes
•	Meal = 15 minutes
•	Water = 10 minutes
Breakfast total:
35 minutes
Supper:
•	Tea/Coffee = 5 minutes
•	Meal = 25 minutes
•	Water = 10 minutes
Supper total:
40 minutes
Total daily estimated usage:
75 minutes
Cylinder capacity
9 kg cylinder:
1,800 estimated minutes
Estimated lifespan
1,800 ÷ 75:
24 days
After 10 days
Estimated usage:
75 × 10 = 750 minutes
Remaining:
1,800 − 750 = 1,050 minutes
Remaining capacity:
1,050 ÷ 1,800 × 100
= 58.3%
Dashboard:
58% estimated gas remaining
________________________________________
38. Important Product Disclaimer
Because the application does not physically measure LPG, the displayed capacity is an estimate.
The application should clearly communicate this without making the interface intimidating.
Suggested wording:
Estimated gas level
Your gas level is calculated from your cylinder size and normal usage estimates.
This protects the product from presenting an estimation as a physical measurement.
________________________________________
39. MVP Success Criteria
The MVP will be considered successful if a user can:
1.	Open the application.
2.	Configure their cylinder.
3.	Select their normal cooking periods.
4.	Select cooking activities.
5.	Enter estimated cooking times.
6.	Complete setup without assistance.
7.	View an automatically calculated gas percentage.
8.	Understand the visual cylinder gauge.
9.	Receive warnings at 25%, 15% and 5%.
10.	Continue using the core application while offline.
The MVP should accomplish these tasks without requiring technical knowledge from the user.
________________________________________
40. Future Roadmap
Version 1.0
Basic LPG estimation and visual gauge.
Version 1.1
Potential usability improvements based on real-world testing.
Version 2.0
Potential account/cloud functionality and enhanced cylinder management.
Version 3.0
Potential LPG dealer marketplace.
Future Hardware Version
Potential integration with physical cylinder weighing/sensing hardware if market validation demonstrates sufficient demand.
iOS
iOS development following validation of the Android MVP.
________________________________________
41. Product Philosophy
The product should follow one central principle:
Keep LPG tracking simple enough that anyone can understand it.
The application should not attempt to solve physical LPG measurement, machine learning prediction or IoT monitoring in the MVP.
Its purpose is much simpler:
User tells the app how they normally use gas → app estimates available usage → app converts that estimate into a visual gas level → app warns the user as the estimated level decreases.
That simplicity is a deliberate product decision, not a technical limitation.
