LPG Cylinder Estimation App
MVP Technical Stack Reference
Version: 1.0
Platform: Android first
Development Approach: AI-assisted development
Architecture: Offline-first, modular and extensible
________________________________________
1. Technical Strategy
The MVP will be developed as a mobile-first application with Android as the initial target platform.
The application will be designed around three principles:
1.	Keep the technology simple.
2.	Keep the core functionality completely offline.
3.	Avoid infrastructure that the MVP does not need.
The application does not require a backend, cloud database, IoT hardware, machine learning or external APIs for its core functionality.
The architecture should, however, leave a clean path for adding online functionality in future versions.
________________________________________
2. Recommended Technology Stack
Layer	Technology	Purpose
Mobile Framework	Flutter	Build the mobile application
Programming Language	Dart	Flutter application development
Local Database	SQLite	Store user and cylinder information locally
Database Access	Drift	Structured and type-safe SQLite access
State Management	Simple Flutter state management initially	Manage application state
Notifications	Flutter local notifications	Local LPG warnings
UI	Flutter Material / Custom Widgets	Application interface
Animation	Flutter Animation Framework	Cylinder liquid-level animation
IDE	Visual Studio Code	Primary development environment
Android Tooling	Android Studio + Android SDK	Android builds, emulation and debugging
Version Control	Git	Source-code version control
Repository	GitHub	Code hosting and documentation
Design	Figma (optional)	UI/UX planning and visual design
AI Development	AI coding assistant	Development assistance and code generation
________________________________________
3. Mobile Framework: Flutter
Selected Technology
Flutter
Flutter will be the primary application development framework.
Why Flutter?
Flutter is appropriate for this project because the application requires:
•	Mobile UI
•	Offline functionality
•	Local data storage
•	Local notifications
•	Custom graphics
•	Animation
•	Forms
•	Calculations
•	Multiple screens
•	Future iOS support
The LPG cylinder gauge is particularly suited to Flutter because Flutter provides strong support for custom UI components and animations.
Future Benefit
The Android MVP can later be extended to iOS while reusing a significant portion of the application code.
________________________________________
4. Programming Language: Dart
Flutter applications are written in Dart.
Dart will therefore be the primary programming language for the project.
The development process should avoid unnecessary advanced Dart patterns during the MVP.
Code should prioritize:
•	Readability
•	Simplicity
•	Clear naming
•	Small reusable functions
•	Separation of responsibilities
This is particularly important because the project will be developed with AI assistance and maintained by a non-traditional developer/Product Lead.
________________________________________
5. Local Database: SQLite
The application will use SQLite for local persistent storage.
SQLite is appropriate because the MVP needs to remember information such as:
•	User profile
•	Internal User ID
•	Cylinder profiles
•	Cylinder sizes
•	Selected cooking periods
•	Selected cooking activities
•	Activity quantities
•	Cooking-time estimates
•	Daily estimated usage
•	Cylinder status
•	Notification status
SQLite operates locally on the user’s device and does not require an internet connection.
________________________________________
6. Database Access: Drift
The recommended SQLite abstraction is Drift.
Drift provides a structured interface for working with SQLite from Flutter.
It will allow the development team/AI coding tools to work with structured application data without manually handling raw SQL throughout the application.
Drift should be used to maintain clear relationships between:
•	Users
•	Cylinders
•	Cooking configurations
•	Usage calculations
•	Notification states
The database design should remain small and appropriate for the MVP.
________________________________________
7. State Management
The MVP should deliberately avoid introducing a complicated state-management architecture.
The application primarily needs to manage:
•	Selected options
•	Form inputs
•	Current cylinder
•	Calculated gas percentage
•	Dashboard state
•	Notification state
A lightweight Flutter state-management approach should therefore be used initially.
A more advanced state-management solution should only be introduced if the application becomes sufficiently complex to justify it.
Principle
Do not introduce a dependency simply because it is popular.
Every package should solve a real problem in the application.
________________________________________
8. Calculation Engine
The LPG calculation engine will be implemented as a separate logical component from the UI.
This is important because the calculation engine represents the core business logic of the application.
Fixed coefficient
320 g/hour
Cylinder capacity
Cylinder grams = Cylinder size in kg × 1,000
Available usage hours
Available hours = Cylinder grams ÷ 320
Available usage minutes
Available minutes = Available hours × 60
Daily usage
Daily usage =
Sum of selected activity duration × quantity
Estimated consumed minutes
Consumed minutes =
Daily usage × elapsed days
Remaining minutes
Remaining minutes =
Available cylinder minutes − consumed minutes
Remaining percentage
Remaining percentage =
Remaining minutes ÷ Available cylinder minutes × 100
The result must be constrained between:
0% and 100%
________________________________________
9. Calculation Example
For a 9 kg cylinder:
9 kg = 9,000 g

9,000 ÷ 320 = 28.125 hours

28.125 × 60 = 1,687.5 minutes
Therefore:
9 kg cylinder = 1,800 estimated usage minutes
If the user estimates:
Breakfast = 35 minutes
Supper = 50 minutes
Then:
Daily usage = 85 minutes
Estimated lifespan:
1,800 ÷ 85 ≈ 21.2 days
The application then progressively decreases the estimated cylinder capacity according to the configured usage model.
________________________________________
10. Local Notifications
The application will use local device notifications.
Notifications will not depend on a backend server.
The three primary thresholds are:
25%
Low-level warning.
15%
Caution warning.
The cylinder visualisation changes to an orange warning state.
5%
Critical warning.
The cylinder visualisation changes to a red critical state.
The application must prevent the same threshold from repeatedly triggering notifications during the same cylinder cycle.
Notification state should therefore be stored locally.
________________________________________
11. Cylinder Visualisation
The dashboard will contain a custom graphical LPG cylinder.
The cylinder should visually represent estimated capacity using a liquid/fill animation.
Normal state
•	Blue/Navy cylinder
•	Yellow/Gold liquid
15% state
•	Cautionary orange indicator/liquid
5% state
•	Blood-red critical indicator/liquid
The percentage should be displayed prominently.
Example:
         63%

       ┌─────┐
       │     │
       │█████│
       │█████│
       │█████│
       │█████│
       │     │
       └─────┘

  Estimated gas remaining
The actual design will be more polished and animated.
Flutter’s animation capabilities should be used rather than relying on a large external animation library unless a specific requirement emerges.
________________________________________
12. Offline-First Architecture
The application must operate without an internet connection.
The core application flow is:
User
  ↓
Flutter UI
  ↓
Calculation Engine
  ↓
SQLite / Drift
  ↓
Dashboard
  ↓
Local Notifications
No external server is required for this flow.
The following must work offline:
•	Initial setup
•	Cylinder configuration
•	Cooking configuration
•	Calculations
•	Dashboard
•	Cylinder gauge
•	Percentage calculation
•	Local notifications
•	Multiple-cylinder management
•	Profile information
________________________________________
13. No Backend for MVP
The MVP will not require:
•	Firebase
•	Supabase
•	AWS
•	OCI
•	Node.js backend
•	REST API
•	GraphQL
•	Cloud database
This is intentional.
The application does not currently require:
•	User authentication
•	Cloud synchronisation
•	Online accounts
•	Dealer accounts
•	Online transactions
Removing the backend significantly reduces:
•	Development complexity
•	Hosting costs
•	Security exposure
•	Maintenance requirements
A backend can be introduced when future functionality genuinely requires one.
________________________________________
14. Future Backend Architecture
Although the MVP will be offline-only, the application should keep its internal architecture modular.
Future online functionality may include:
Flutter Mobile App
        │
        ▼
     Backend API
        │
   ┌────┴────┐
   │         │
Database   Services
   │         │
   ├── Users
   ├── Dealers
   ├── Orders
   └── Products
This would support the future LPG marketplace.
The MVP should therefore avoid tightly coupling UI components directly to future external services.
________________________________________
15. Advertising Considerations
Advertising is not a core MVP function.
However, the application architecture should allow future integration with an advertising SDK.
The future advertising layer should be isolated from the core calculation engine.
Advertising must never interfere with:
•	Gas-level calculations
•	Critical warnings
•	Dashboard usability
•	Notification delivery
•	Important user interactions
Potential advertising locations can be evaluated after the MVP has been validated.
________________________________________
16. Future Marketplace
The application will eventually have the potential to become an LPG marketplace connecting users with LPG dealers.
Potential future functionality:
•	Dealer registration
•	Dealer profiles
•	LPG products
•	Pricing
•	Availability
•	Location
•	Orders
•	Delivery
•	Purchase confirmation
•	Notifications
•	Payments
This functionality is outside the MVP.
The MVP should nevertheless maintain clean boundaries between:
Core LPG estimation
and
Future commercial services
This prevents marketplace functionality from unnecessarily complicating the initial application.
________________________________________
17. Development Environment
Primary IDE
Visual Studio Code
VS Code will be the preferred development environment because it is lightweight and works well with Flutter development and AI coding assistants.
Android Development Tools
Android Studio
Android Studio will provide:
•	Android SDK
•	Android Emulator
•	Android build tools
•	Device debugging
•	APK/AAB build capabilities
Android Studio does not need to be the primary coding environment.
It will primarily provide Android-specific tooling.
________________________________________
18. Git and GitHub
The entire application will be managed using Git.
GitHub will act as the primary source-code repository.
The repository should contain:
README.md
PRD
Technical Documentation
Source Code
Database Documentation
Architecture Documentation
UI Documentation
Setup Instructions
Release Notes
Development history should be maintained through meaningful commits.
Example:
feat: add cylinder size selection

feat: implement LPG calculation engine

feat: add dashboard gas gauge

feat: implement 25 percent notification

fix: prevent negative cylinder percentage
________________________________________
19. AI-Assisted Development
Because the project does not have a dedicated developer, AI coding tools will form part of the development workflow.
AI may assist with:
•	Code generation
•	Debugging
•	Refactoring
•	Documentation
•	Test creation
•	Flutter implementation
•	Database implementation
•	UI implementation
•	Build troubleshooting
However, AI-generated code should not automatically be accepted.
Each generated feature should be:
1.	Understood at a basic level.
2.	Tested.
3.	Reviewed against the PRD.
4.	Committed to Git.
5.	Documented where appropriate.
The Product Lead should remain responsible for deciding what the application should do, while AI assists with how that functionality is implemented.
________________________________________
20. Testing Strategy
Testing should be introduced from the beginning rather than waiting until the application is complete.
Testing should include:
Calculation testing
Verify:
•	2 kg calculations
•   3 kg calculations
•	5 kg calculations
•	9 kg calculations
•   14 kg calculations
•	19 kg calculations
•	Zero usage
•	Normal usage
•	High usage
•	25% threshold
•	15% threshold
•	5% threshold
•	0% boundary
UI testing
Verify:
•	Selection controls
•	Dropdowns
•	Forms
•	Dashboard
•	Cylinder animation
•	Warning states
Offline testing
The application should be tested with:
•	Wi-Fi disabled
•	Mobile data disabled
•	Device restarted
•	Application reopened
The core functionality must continue to work.
________________________________________
21. Android Build and Distribution
The initial production target is:
Google Play Store
The application should ultimately be packaged as an Android App Bundle:
.aab
Development builds may use:
.apk
The application should follow Google Play requirements regarding:
•	Permissions
•	Privacy
•	Security
•	App signing
•	Target Android API requirements
•	Data disclosure
•	Advertising disclosures when ads are eventually introduced
________________________________________
22. Future iOS Support
Flutter is being selected partly because the product may later be released on iOS.
The application should avoid unnecessary Android-specific implementation unless required.
Platform-specific functionality should be isolated where possible.
The long-term structure should therefore be:
Shared Flutter Code
        │
   ┌────┴────┐
   │         │
Android     iOS
This should allow significant reuse of the application’s core logic and UI.
________________________________________
23. Proposed Application Architecture
The initial architecture should be simple but structured.
lib/
│
├── main.dart
│
├── core/
│   ├── constants/
│   ├── theme/
│   └── utilities/
│
├── models/
│   ├── user.dart
│   ├── cylinder.dart
│   └── cooking_usage.dart
│
├── database/
│   ├── database.dart
│   └── tables/
│
├── services/
│   ├── calculation_service.dart
│   └── notification_service.dart
│
├── screens/
│   ├── onboarding/
│   ├── dashboard/
│   ├── cylinders/
│   ├── notifications/
│   └── profile/
│
└── widgets/
    ├── cylinder_gauge.dart
    ├── selection_card.dart
    └── usage_input.dart
This structure is a starting point and can be adjusted during development.
The objective is to prevent the entire application from becoming one large source file.
________________________________________
24. Dependency Philosophy
The project should follow a minimum dependency principle.
Before adding a package, the development team should ask:
“Do we genuinely need this package?”
Avoid unnecessary dependencies because every additional package creates:
•	Maintenance requirements
•	Potential security issues
•	Version conflicts
•	Upgrade requirements
•	Additional complexity
Flutter’s built-in capabilities should be preferred whenever they are sufficient.
________________________________________
25. MVP Technical Architecture Summary
                 ┌──────────────────────┐
                 │     Flutter App      │
                 │                      │
                 │   Android MVP        │
                 └──────────┬───────────┘
                            │
             ┌──────────────┼──────────────┐
             │              │              │
             ▼              ▼              ▼
          UI Layer    Calculation Engine   Local
                                      Storage
             │              │              │
             │              │           SQLite
             │              │           + Drift
             │              │
             └──────────────┼──────────────┘
                            │
                            ▼
                   Local Notifications
________________________________________
26. Technology Decision
The MVP technology stack is therefore:
Flutter + Dart + SQLite/Drift + Local Notifications + Git/GitHub
with:
VS Code + Android Studio + AI coding tools
as the development environment.
No backend or cloud infrastructure is required for the MVP.
________________________________________
27. Technical Philosophy
The technology stack should support the same philosophy as the product itself:
Simple enough to build, simple enough to maintain, and flexible enough to grow.
The MVP should not be engineered as though it already has millions of users.
It should first prove that the core concept works:
User inputs their LPG usage → application calculates estimated capacity → user sees a simple visual gas gauge → application warns them as the estimated level decreases.
Once that core experience has been validated with real users, technical complexity can be introduced only where the product genuinely requires it.
