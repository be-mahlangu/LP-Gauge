LPG Cylinder Estimation App
MVP AI-Assisted Development & Execution Plan
Version: 1.0
Development Model: AI-Assisted Development
Primary AI Development Tool: Cursor
Framework: Flutter
Language: Dart
Database: SQLite + Drift
Initial Platform: Android
MVP Gas Consumption Coefficient: 320 g/hour
________________________________________
1. Purpose of This Document
This document defines how the MVP will be developed using AI coding tools.
It establishes:
•	What the AI Assistant is allowed to do 
•	What the AI Assistant must not do 
•	The order in which features are developed 
•	How each feature is tested 
•	When the AI is allowed to continue 
•	Who controls development pace 
•	How changes are approved 
•	How GitHub is used 
•	How the AI should respond when requirements are unclear 
The most important principle is:
The AI Assistant does not control the development process. The Product Lead does.
The AI is the developer.
The Product Lead is the decision-maker.
________________________________________
2. Development Philosophy
This project will not be developed using a "build the entire application and test it at the end" approach.
Instead, development will happen in controlled increments.
The process is:
PLAN
 ↓
BUILD ONE FEATURE
 ↓
TEST
 ↓
PRODUCT LEAD APPROVAL
 ↓
COMMIT TO GITHUB
 ↓
NEXT FEATURE
The AI must not automatically continue into the next major feature.
________________________________________
3. The Golden Rule
STOP AFTER EVERY MAJOR FEATURE
This is the most important instruction in the entire development process.
After completing a feature, the AI Assistant must:
1.	Stop coding. 
2.	Explain what was built. 
3.	Explain how it works. 
4.	Run automated tests where applicable. 
5.	Tell the Product Lead exactly what must be manually tested. 
6.	Wait for the Product Lead's approval. 
The AI must not continue automatically.
________________________________________
4. Product Lead Authority
The Product Lead has final authority over:
•	Feature priority 
•	Product behaviour 
•	UI decisions 
•	Calculation rules 
•	Scope 
•	Acceptance criteria 
•	Whether a feature is complete 
•	Whether development proceeds 
The AI Assistant must never assume that:
"This would probably be useful."
means:
"Build it."
If a feature is not explicitly authorised, the AI should ask before implementing it.
________________________________________
5. AI Assistant Operating Rules
The AI Assistant must follow these rules throughout development.
Rule 1: Do not make product assumptions
If requirements are unclear:
STOP AND ASK.
Do not invent functionality.
________________________________________
Rule 2: Do not build ahead
If Feature 1 is being tested, do not begin Feature 2.
________________________________________
Rule 3: Do not refactor unnecessarily
Do not rewrite working code merely because another implementation is technically preferable.
________________________________________
Rule 4: Do not introduce unnecessary dependencies
Before adding a package:
Explain why it is required and wait for approval if it materially changes the architecture.
________________________________________
Rule 5: Do not change the calculation model
The coefficient is:
320 g/hour
The AI must not change this value without explicit Product Lead approval.
________________________________________
Rule 6: Do not silently change requirements
If implementation conflicts with the PRD:
STOP.
Explain the conflict.
Ask for a decision.
________________________________________
Rule 7: Test before moving forward
A feature is not complete merely because:
"the code compiles."
It must satisfy its acceptance criteria.
________________________________________
6. Recommended Development Environment
The development environment should consist of:
Cursor
Primary AI-assisted development environment.
Cursor's Agent can inspect the repository, modify files, run commands and help implement features. 
Flutter
Application framework.
Flutter officially supports development through VS Code and provides Flutter/Dart tooling for compiling, deploying and debugging applications. 
Android Studio
Used primarily for:
•	Android SDK 
•	Emulator 
•	Device debugging 
•	Android build tools 
GitHub
Used for:
•	Version control 
•	Backup 
•	Development history 
•	Documentation 
•	Reverting mistakes 
________________________________________
7. Cursor Project Rules
Before serious development begins, the project should contain a persistent AI instruction file.
Recommended:
AGENTS.md
or Cursor project rules:
.cursor/
└── rules/
Cursor supports project rules specifically for persistent project-specific instructions, and AGENTS.md can also be used as a straightforward project instruction file. 
This is extremely important.
Instead of repeatedly telling the AI:
"Don't do this."
we put the instruction into the project itself.
________________________________________
8. What the AI's Permanent Instructions Should Establish
The project's AI rules should state things such as:
You are the development assistant for the LPG Cylinder Estimation App.

The Product Lead controls product decisions and development pace.

Never implement unrequested features.

Never proceed to the next development phase without explicit approval.

When requirements are ambiguous, stop and ask.

Use the approved PRD as the source of truth.

Use 320 g/hour as the approved LPG consumption coefficient.

Do not introduce unnecessary dependencies.

Do not modify approved functionality without permission.

After completing each feature:
1. Run relevant tests.
2. Report what changed.
3. Report test results.
4. Provide manual testing instructions.
5. STOP and wait for approval.
This becomes the AI's operating contract.
________________________________________
9. Development Method: Feature Gates
Every major feature will have a Feature Gate.
A feature cannot pass the gate until:
Gate A: Implementation
The AI has implemented the requested functionality.
Gate B: Automated Testing
Relevant automated tests pass.
Gate C: Manual Testing
The Product Lead tests the application.
Gate D: Acceptance
The Product Lead confirms:
Approved. Proceed.
Only then can the next feature begin.
________________________________________
10. Feature Development Cycle
Every feature follows this cycle:
FEATURE REQUEST
      ↓
AI PLANS
      ↓
PRODUCT LEAD REVIEWS
      ↓
AI BUILDS
      ↓
AI TESTS
      ↓
PRODUCT LEAD TESTS
      ↓
BUGS?
 ┌────┴────┐
YES        NO
 ↓          ↓
FIX       APPROVE
 ↓          ↓
TEST       GIT COMMIT
             ↓
         NEXT FEATURE
________________________________________
11. Phase 0: Project Setup
Before building application functionality, the AI should establish the development environment.
AI tasks
•	Create Flutter project 
•	Configure Android project 
•	Configure Git 
•	Create GitHub repository 
•	Establish folder structure 
•	Create README.md 
•	Create AGENTS.md 
•	Add project documentation 
•	Verify Flutter installation 
•	Verify Android build 
•	Run default application 
Flutter's official setup process supports creating and testing a Flutter project through VS Code. 
Acceptance Test
The application must:
•	Compile successfully 
•	Launch on Android 
•	Display the initial Flutter application 
•	Run without errors 
Gate
STOP.
Product Lead verifies the development environment.
________________________________________
12. Phase 1: Application Shell
The next objective is to create the basic application structure.
Do not build calculations yet.
Do not build the database yet.
Create:
•	App theme 
•	Colour system 
•	Typography 
•	Navigation structure 
•	Basic screen placeholders 
Screens:
Home
Notifications
Cylinders
Profile
Marketplace
Marketplace remains a placeholder.
Acceptance Test
Product Lead verifies:
•	Screens exist 
•	Navigation works 
•	Colours are correct 
•	Typography is correct 
•	Application opens without errors 
Gate
STOP.
________________________________________
13. Phase 2: Onboarding Flow
This is the first real user workflow.
Build:
Step 1
Cylinder size.
2 KG
3 KG
5 kg
9 KG
19 KG
Step 2
Cooking periods.
Breakfast
Lunch
Dinner
Supper
Step 3
Cooking activities.
Tea/Coffee
Meal
Water
Step 4
Cooking-time input.
Example:
Tea/Coffee = 5 minutes
Meal = 15 minutes
Water = 10 minutes
Acceptance Test
The Product Lead must be able to complete the entire onboarding process manually.
The entered information must appear correctly on screen.
Gate
STOP.
________________________________________
14. Phase 3: Calculation Engine
This is the most important technical feature.
Build the calculation engine before connecting it to the dashboard.
The AI should first create pure calculation functions.
________________________________________
14.1 Gas Coefficient
The approved coefficient is:
320 g/hour
This must be treated as a fixed V1 constant.
________________________________________
14.2 Cylinder Capacity
Formula:
Cylinder grams =
Cylinder size × 1,000
________________________________________
14.3 Available Minutes
Available hours =
Cylinder grams ÷ 320
Then:
Available minutes =
Available hours × 60
Example:
9 KG
9 × 1,000
= 9,000 g

9,000 ÷ 320
= 28.125 hours

28.125 × 60
= 1,687.5 minutes
Therefore:
9 KG = approximately 1,688 estimated usage minutes
________________________________________
15. Daily Usage Calculation
The AI must calculate each activity:
Quantity × Minutes
Example:
Tea/Coffee × 2 × 5
= 10 minutes

Meal × 1 × 15
= 15 minutes

Water × 1 × 10
= 10 minutes
Therefore:
Breakfast = 35 minutes
All enabled periods are then added.
________________________________________
16. Remaining Gas Calculation
The application calculates:
Remaining minutes =
Total cylinder minutes − estimated consumed minutes
Then:
Remaining percentage =
Remaining minutes ÷ total cylinder minutes × 100
The result must be constrained between:
0%
and
100%
________________________________________
17. Calculation Engine Testing
The AI must create automated tests for known examples.
Minimum test cases:
Test	Expected
2 kg  = 375 minutes
3 kg  = 562.5 minutes
5 kg  = 937.5 minutes
9 kg  = 1687.5 minutes
14 kg = 2625 minutes
19 kg = 3562.5 minutes
0% remaining	0%
Full cylinder	100%
Negative remaining	0%
Above full	100%
The Product Lead should also manually verify several calculations using a calculator.
Gate
STOP.
Do not connect the calculation engine to the UI until the Product Lead approves the mathematical results.
________________________________________
18. Phase 4: Local Database
Only after the calculation engine works should the AI implement persistent storage.
Implement:
users
cylinders
usage_configs
cooking_activities
notifications
The database schema already defined in the Database Specification should be treated as the source of truth.
Acceptance Test
Product Lead should:
1.	Create a cylinder. 
2.	Enter usage information. 
3.	Close the application. 
4.	Reopen it. 
5.	Confirm the information remains. 
Gate
STOP.
________________________________________
19. Phase 5: Connect Database → Calculation Engine
Now connect:
User Input
     ↓
Database
     ↓
Calculation Engine
     ↓
Calculated Result
The application should now calculate from persisted user information, not temporary screen values.
Acceptance Test
Create a cylinder.
Enter usage.
Close application.
Reopen.
Confirm:
The calculation remains correct.
Gate
STOP.
________________________________________
20. Phase 6: Dashboard
Now build the main dashboard.
The dashboard should display:
•	Gas percentage 
•	Cylinder graphic 
•	Cylinder size 
•	Estimated remaining time/days 
•	Current status 
The dashboard should consume the calculation engine's output.
It should not perform its own gas calculations.
________________________________________
21. Phase 7: Cylinder Animation
Connect:
Calculated %
       ↓
Cylinder Fill Level
Examples:
100% → full
75%  → three quarters
50%  → half
25%  → quarter
5%   → almost empty
The animation should smoothly transition between states.
Gate
Product Lead manually tests different percentages.
________________________________________
22. Phase 8: Notification System
Implement:
25%
15%
5%
The application should trigger the appropriate notification when the calculated level reaches the threshold.
It must not repeatedly generate the same notification.
Testing
The AI should provide a test method that allows the Product Lead to simulate threshold conditions without waiting days for a real cylinder to deplete.
This is important.
Never make the Product Lead wait for the actual usage cycle just to test a notification.
________________________________________
23. Phase 9: Multiple Cylinders
Only after the single-cylinder experience works should multiple cylinders be introduced.
Implement:
•	Add cylinder 
•	View cylinders 
•	Switch cylinder 
•	Edit cylinder 
•	Delete/deactivate cylinder 
Each cylinder must maintain its own:
•	Size 
•	Start date 
•	Usage configuration 
•	Calculated percentage 
•	Notifications 
________________________________________
24. Phase 10: Error Handling
Once the core functionality works, the AI should handle common errors.
Examples:
•	Missing input 
•	Invalid cooking time 
•	No cylinder configured 
•	Invalid cylinder configuration 
•	Database failure 
•	Notification failure 
The user should receive understandable messages.
Technical errors should be logged separately.
________________________________________
25. Phase 11: Offline Testing
The application must be tested with:
Wi-Fi OFF
Mobile Data OFF
Verify:
•	Dashboard works 
•	Calculations work 
•	Database works 
•	Notifications work 
•	Navigation works 
•	Cylinder data remains available 
If any core functionality requires internet access:
STOP AND FIX IT.
________________________________________
26. Phase 12: UI Refinement
Only after functionality works should we spend significant effort polishing the interface.
Review:
•	Typography 
•	Spacing 
•	Buttons 
•	Icons 
•	Cylinder illustration 
•	Animation 
•	Warning colours 
•	Accessibility 
•	Screen sizes 
This prevents us from spending hours polishing a feature that later needs to be rebuilt.
________________________________________
27. Phase 13: Full MVP Testing
At this stage, test the application as a real user.
Scenario
1.	Install app. 
2.	Open app. 
3.	Create profile. 
4.	Select 9 KG cylinder. 
5.	Select Breakfast. 
6.	Select Supper. 
7.	Select cooking activities. 
8.	Enter cooking times. 
9.	Complete setup. 
10.	View dashboard. 
11.	Verify calculation. 
12.	Close application. 
13.	Reopen. 
14.	Verify calculation remains. 
15.	Simulate 25%. 
16.	Verify notification. 
17.	Simulate 15%. 
18.	Verify warning. 
19.	Simulate 5%. 
20.	Verify critical state. 
________________________________________
28. AI Testing Requirements
The AI must not simply say:
"I tested it."
Every completed feature should produce a testing report.
Example:
FEATURE:
Gas calculation engine

IMPLEMENTED:
Cylinder capacity and remaining percentage calculations.

AUTOMATED TESTS:
12/12 passed.

MANUAL TEST REQUIRED:
Verify 9 KG cylinder calculation.

EXPECTED:
1,687.5 estimated minutes.

CURRENT STATUS:
Awaiting Product Lead approval.
Then:
STOP.
________________________________________
29. Product Lead Testing Requirements
The Product Lead should test the actual application, not simply trust the AI's report.
The Product Lead does not need to understand the source code.
Testing should focus on:
Does the application behave the way the product specification says it should?
________________________________________
30. Bug Handling Process
When a bug is discovered:
BUG FOUND
   ↓
STOP CURRENT DEVELOPMENT
   ↓
DOCUMENT BUG
   ↓
AI INVESTIGATES
   ↓
AI PROPOSES FIX
   ↓
PRODUCT LEAD APPROVES
   ↓
AI FIXES
   ↓
TEST
   ↓
APPROVE
The AI should not use a bug as an excuse to redesign unrelated parts of the application.
________________________________________
31. GitHub Strategy
A Git commit should be created after every approved milestone.
Example:
v0.1 Project setup
v0.2 Application shell
v0.3 Onboarding
v0.4 Calculation engine
v0.5 Local database
v0.6 Dashboard
v0.7 Notifications
v0.8 Multiple cylinders
v0.9 Testing
v1.0 MVP
This creates recovery points.
If the AI later destroys something:
We can return to a known working version.
________________________________________
32. The Golden Development Loop
The entire project should operate according to this loop:
       PRODUCT LEAD
            │
            ▼
      DEFINE FEATURE
            │
            ▼
       AI PLANS IT
            │
            ▼
    PRODUCT LEAD REVIEWS
            │
            ▼
         AI BUILDS
            │
            ▼
       AI TESTS CODE
            │
            ▼
    PRODUCT LEAD TESTS
            │
       ┌────┴────┐
       │         │
     FAIL       PASS
       │         │
       ▼         ▼
    AI FIXES   APPROVE
       │         │
       └────┐    ▼
            │  GIT COMMIT
            │    │
            └────┤
                 ▼
            NEXT FEATURE
________________________________________
33. What the AI Must Never Do
The AI must never:
•	Build the entire application in one request. 
•	Decide the product roadmap itself. 
•	Add unrequested features. 
•	Change the LPG coefficient. 
•	Replace the approved calculation formula. 
•	Introduce a backend without approval. 
•	Add unnecessary packages. 
•	Refactor working systems unnecessarily. 
•	Continue developing while a previous feature is awaiting approval. 
•	Claim a feature works without testing it. 
•	Hide errors. 
•	Delete working functionality without approval. 
________________________________________
34. What the Product Lead Should Say to the AI
Instead of:
"Build the app."
Give the AI a controlled instruction:
"Implement Phase 1 only. Do not begin Phase 2. First inspect the existing project and create an implementation plan. Do not write code until I approve the plan."
Then after approval:
"Implement the approved Phase 1 plan only. When complete, run the relevant tests and provide me with a manual testing checklist. Do not proceed beyond Phase 1."
After testing:
"Phase 1 approved. Commit the changes to Git and prepare the plan for Phase 2. Do not implement Phase 2 yet."
This keeps you in control.
________________________________________
35. The AI's Required Response After Every Feature
The AI should always finish with:
1. What I changed
Short summary.
2. Files changed
List them.
3. Tests performed
List automated tests.
4. Test results
Pass/fail.
5. Manual testing required
Give precise instructions.
6. Known issues
List anything unresolved.
7. Status
One of:
READY FOR PRODUCT TESTING
or
BLOCKED
The AI must not say:
"Next I'll build..."
unless the Product Lead has explicitly approved proceeding.
________________________________________
36. Recommended Development Order
The final development sequence is:
Order	Feature	Gate
0	Development environment	Product Lead approval
1	Flutter application shell	Test
2	UI theme/design system	Test
3	Onboarding flow	Test
4	Calculation engine	Critical test
5	Database	Test
6	Database + calculation integration	Test
7	Dashboard	Test
8	Cylinder visualisation	Test
9	Depletion animation	Test
10	Notifications	Critical test
11	Multiple cylinders	Test
12	Error handling	Test
13	Offline validation	Critical test
14	UI refinement	Test
15	Full MVP testing	Final gate
16	Release preparation	Product Lead approval
17	MVP release	Launch
________________________________________
37. Most Important Development Principle
The project should not be:
AI builds → Product Lead discovers everything at the end.
It should be:
AI builds → Product Lead tests → Product Lead approves → AI continues.
That distinction is critical.
________________________________________
38. Final Operating Model
The Product Lead controls:
WHAT
WHEN
WHY
The AI Assistant controls:
HOW
The AI may recommend technical solutions, but recommendations are not automatically requirements.
The Product Lead remains responsible for approving them.
________________________________________
39. Definition of "Done"
A feature is only considered DONE when:
•	The requested functionality is implemented. 
•	The code compiles. 
•	Relevant automated tests pass. 
•	Manual testing has been completed. 
•	Acceptance criteria have been met. 
•	Known bugs are resolved or explicitly accepted. 
•	The Product Lead approves the feature. 
•	The approved version is committed to GitHub. 
Until all of these conditions are met:
The feature is NOT DONE.
________________________________________
40. Final MVP Execution Principle
This project should be developed like a controlled construction project, not like an AI free-for-all.
The AI is capable of building large amounts of software very quickly. That is precisely why we need to control its pace.
The objective is not:
Build as much as possible as quickly as possible.
The objective is:
Build one verified piece at a time until we have a working product.
That is the execution philosophy for the LPG Cylinder Estimation App MVP.

