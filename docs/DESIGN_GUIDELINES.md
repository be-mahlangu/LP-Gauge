LPG Cylinder Estimation App
UI/UX & Visual Design Guidelines
MVP Version 1.0
Document Purpose:
This document defines the visual identity, UI components, interaction principles, layouts, colours, typography, iconography, animations and accessibility requirements for the LPG Cylinder Estimation App MVP.
The purpose is to ensure that every screen built during development follows one consistent design language.
________________________________________
1. Design Vision
The application should feel:
Simple. Trustworthy. Modern. Familiar.
The user should not feel like they are using a complicated technical application.
The primary audience includes household LPG users who may not be highly comfortable with technology.
Therefore, the design should prioritise:
•	Simplicity
•	Readability
•	Clear actions
•	Large enough touch targets
•	Minimal navigation
•	Strong visual feedback
•	Familiar interaction patterns
•	Very little unnecessary information
Core design principle
The user should understand the status of their gas cylinder within seconds of opening the app.
The dashboard is therefore the most important screen in the application.
________________________________________
2. Design Personality
The visual personality should combine:
Professional
The application should look trustworthy and reliable.
Friendly
It should not feel like enterprise software or a technical monitoring system.
Minimalist
Only information necessary to complete the user's task should be displayed.
Practical
Visual elements should communicate useful information rather than simply decorate the interface.
Mature
The design should appeal to adults and households rather than looking like a gaming or social-media application.
________________________________________
3. Target User Experience
The interface should accommodate a user who may be:
•	Approximately 50 years old
•	Comfortable with basic smartphone functions
•	Uncomfortable with complex applications
•	Primarily interested in one thing: "How much gas do I have left?"
The user should never need to understand:
•	LPG consumption coefficients
•	Mathematical formulas
•	Databases
•	Estimated grams/hour
•	Technical calculations
The application performs all calculations behind the scenes.
________________________________________
4. Design Language
The design language is:
Clean + Compact + Spacious + Professional
The interface should use:
•	White backgrounds
•	Navy primary actions
•	Gold LPG indicators
•	Soft grey supporting surfaces
•	Thin borders
•	Small amounts of shadow
•	Rounded but restrained components
Avoid excessive:
•	Gradients
•	Glassmorphism
•	Heavy shadows
•	Decorative patterns
•	Large illustrations
•	Bright colours
•	Complex animations
________________________________________
5. Colour System
The application's primary palette is fixed.
Colour	Hex	Primary Use
Navy	#0B2347	Primary actions, headings, cylinder
Gold	#EEC033	LPG liquid/fill, accents
Slate	#3D485E	Body text
White	#FFFFFF	Main background
Soft Grey	#F4F5F7	Cards and secondary surfaces
Border Grey	#D9DDE3	Borders and dividers
Muted Grey	#7B8493	Secondary text
Warning colours
Additional colours are reserved for cylinder depletion states.
Caution Orange
Used when the cylinder reaches 15% or below.
Hex: #F59E0B
Critical Red
Used when the cylinder reaches 5% or below.
Hex: #DC2626
These colours should be used sparingly.
They should communicate urgency rather than become general UI colours.
________________________________________
6. Colour Hierarchy
The application should generally follow this hierarchy:
Primary
Navy
Used for:
•	Main buttons
•	Page headings
•	Important labels
•	Cylinder body
•	Navigation emphasis
Secondary
Gold
Used primarily for:
•	Gas/liquid level
•	Capacity indicators
•	Selected visual accents
Neutral
White / Soft Grey
Used for:
•	Backgrounds
•	Cards
•	Sections
•	Supporting surfaces
Warning
Orange
Used for:
•	15% warning
•	Caution states
Critical
Red
Used for:
•	5% warning
•	Critical states
________________________________________
7. Colour Usage Rule
The interface should remain predominantly white.
A recommended visual balance is approximately:
70–80% neutral/white
15–20% navy/slate
5–10% gold/warning colours
The application should never become visually dominated by gold, orange or red.
________________________________________
8. Typography
Primary Typeface
Use:
Inter
as the preferred typeface.
Acceptable alternatives:
•	Aptos
•	Roboto
•	Another clean modern sans-serif
Inter should be used consistently throughout the application.
________________________________________
9. Typography Hierarchy
Display / Gas Percentage
Used for the main dashboard percentage.
Example:
73%
Characteristics:
•	Large
•	Bold
•	Navy
•	Highly visible
This is the most important piece of text on the dashboard.
________________________________________
Page Heading
Example:
Your Gas Cylinder
Characteristics:
•	Strong weight
•	Navy
•	Clear hierarchy
________________________________________
Section Heading
Example:
Breakfast
Characteristics:
•	Medium/bold
•	Navy
•	Smaller than page headings
________________________________________
Body Text
Example:
Select the times you normally use your stove.
Characteristics:
•	Regular weight
•	Slate
•	Highly readable
________________________________________
Supporting Text
Example:
Estimated based on your usual usage.
Characteristics:
•	Smaller
•	Muted grey
•	Secondary importance
________________________________________
10. Typography Principles
Avoid:
•	Excessive uppercase text
•	Decorative fonts
•	Italics for important information
•	Extremely thin fonts
•	Long blocks of text
The user should be able to scan the interface rather than read large amounts of information.
________________________________________
11. Spacing System
The interface should use consistent spacing.
Recommended base unit:
4 px
Common spacing values:
•	4 px
•	8 px
•	12 px
•	16 px
•	20 px
•	24 px
•	32 px
Most components should use:
16–24 px
of spacing.
________________________________________
12. Screen Margins
Mobile screens should generally use:
16–20 px horizontal padding
This creates enough breathing room without wasting screen space.
Important content should never sit directly against the screen edge.
________________________________________
13. Corner Radius
Use restrained rounded corners.
Recommended values:
•	Small controls: 6–8 px
•	Cards: 10–12 px
•	Larger containers: 12–16 px
Avoid excessively rounded "pill" interfaces unless there is a functional reason.
________________________________________
14. Borders
Borders should be subtle.
Default border:
#D9DDE3
Recommended:
1 px
Borders should help define components without visually dominating the screen.
________________________________________
15. Shadows
Use shadows sparingly.
Cards should generally rely on:
•	White/grey contrast
•	Thin borders
rather than heavy shadows.
If shadows are used:
•	Keep them subtle
•	Use low opacity
•	Avoid large floating-card effects
________________________________________
16. Buttons
Primary buttons should use:
Navy #0B2347
with white text.
Example:
Continue
Button characteristics
•	Medium height
•	Clear text
•	Subtle rounded corners
•	Strong contrast
•	Comfortable touch area
Buttons should never be excessively small.
________________________________________
17. Secondary Buttons
Secondary actions may use:
•	White background
•	Navy text
•	Border Grey outline
Example:
Edit Cylinder
The primary action should always be visually stronger than secondary actions.
________________________________________
18. Selection Controls
The onboarding flow contains multiple selection stages.
Selection controls must clearly communicate:
Selected
versus
Not selected
Example:
☑ Breakfast
☐ Lunch
☑ Supper
Selected controls should use the application's navy colour.
The selection state should be visually obvious even without relying solely on colour.
________________________________________
19. Checkboxes
Checkboxes should be:
•	Compact
•	Clearly visible
•	Easy to tap
•	Consistent throughout the application
Selected state:
•	Navy background
•	White checkmark
Unselected state:
•	White background
•	Grey border
________________________________________
20. Dropdowns
Dropdown menus should be used when the user needs to select from a defined list.
Examples:
•	Cylinder size
•	Quantity
•	Cooking activity
Dropdowns should have:
•	Clear label
•	Visible current selection
•	Downward indicator
•	Simple list presentation
Avoid nested dropdowns.
________________________________________
21. Input Fields
Cooking-time inputs should use clear numeric input fields.
Example:
Tea/Coffee
[ 5 ] minutes
The input should automatically use a numeric keyboard where supported.
Users should not need to type:
"5 minutes"
They should only enter:
5
The interface adds the "minutes" context.
________________________________________
22. Input Validation
Invalid values should be handled immediately.
Examples:
Empty:
Please enter a cooking time.
Negative:
Cooking time must be greater than 0 minutes.
Invalid characters:
Please enter a number.
Errors should be displayed close to the relevant input.
________________________________________
23. Onboarding Design
The onboarding process should feel like a short conversation rather than a complicated configuration form.
The user should answer one clear question at a time.
Recommended structure:
Step 1
What size is your gas cylinder?
Step 2
When do you normally use your stove?
Step 3
What do you normally cook or heat?
Step 4
How long does each activity normally take?
Each screen should have one primary purpose.
________________________________________
24. Progress Indicator
The onboarding process should show the user's progress.
Example:
Step 2 of 4
Or:
● ● ○ ○
This reassures the user that the setup process has a defined endpoint.
________________________________________
25. Onboarding Navigation
Primary navigation:
Continue
Secondary navigation where appropriate:
Back
Avoid presenting multiple competing actions.
The user should always know what to do next.
________________________________________
26. Dashboard Design
The dashboard is the most important screen.
It should immediately answer:
How much gas do I have left?
Recommended hierarchy:
Good afternoon

Estimated gas remaining

              73%

          ┌─────────┐
          │         │
          │ ███████ │
          │ ███████ │
          │ ███████ │
          │ ███████ │
          │         │
          └─────────┘

       About 13 days left

       9 KG Cylinder
The exact visual arrangement may change during prototyping.
________________________________________
27. Gas Cylinder Graphic
The cylinder should be the visual centrepiece of the dashboard.
Cylinder body
Colour:
Navy #0B2347
Liquid
Colour:
Gold #EEC033
The liquid level should correspond directly to the calculated percentage.
For example:
80%
Liquid fills approximately 80% of the cylinder.
40%
Liquid fills approximately 40%.
10%
Liquid fills approximately 10%.
The graphic should not imply physical accuracy beyond the application's estimated percentage.
________________________________________
28. Cylinder Animation
The liquid should animate smoothly when the estimated capacity changes.
Example:
75% → 70%
Instead of instantly jumping to 70%, the liquid can smoothly transition downward.
The animation should be:
•	Smooth
•	Subtle
•	Short
•	Functional
Avoid dramatic or distracting effects.
________________________________________
29. Depletion States
Normal
Above 15%
Cylinder:
Navy
Liquid:
Gold
________________________________________
Warning
15% or below
Cylinder:
Navy
Liquid:
Orange
Supporting message:
Your gas is running low
________________________________________
Critical
5% or below
Cylinder:
Navy
Liquid:
Red
Supporting message:
Your gas is critically low
________________________________________
30. Percentage Display
The percentage should always be easy to see.
Example:
63%
The percentage should be more visually prominent than:
•	Cylinder size
•	Estimated days
•	Supporting information
The user should not need to interpret the graphic alone.
________________________________________
31. Estimated Time Remaining
The dashboard should optionally show:
Approximately 13 days remaining
This gives the user a practical interpretation of the percentage.
The percentage answers:
"How much?"
The estimated time answers:
"How long?"
________________________________________
32. Dashboard Cylinder Information
The active cylinder should be identifiable.
Example:
9 KG Cylinder
If the user has multiple cylinders:
Kitchen Cylinder
or another user-defined name can be used in future versions.
________________________________________
33. Navigation Design
The primary navigation should remain simple.
Core destinations:
•	Home
•	Notifications
•	Cylinders
•	Profile
•	Marketplace
The navigation should not overwhelm the user.
The Home screen should always remain easily accessible.
________________________________________
34. Navigation Icons
Icons should use simple line-style designs.
Examples:
•	Home
•	Bell
•	Cylinder
•	User/Profile
•	Market/Store
Icons should be:
•	Small
•	Consistent
•	Simple
•	Easy to recognise
Avoid decorative icon styles.
________________________________________
35. Notifications Screen
The Notifications screen should display alerts chronologically.
Example:
Today
Gas level: 15%
Your estimated gas level is getting low.
________________________________________
Gas level: 25%
Your estimated gas level has reached the low-level warning.
Notifications should be short and understandable.
________________________________________
36. Cylinder Management Screen
The Cylinders screen should show the user's cylinders as simple cards.
Example:
Kitchen Cylinder
9 KG
63% remaining
[View]
________________________________________
Heater Cylinder
19 KG
81% remaining
[View]
The user should be able to select a cylinder to view its dashboard.
________________________________________
37. Profile Screen
The Profile screen should remain simple.
Potential information:
User ID
LP-00012345
Other profile settings can be added later.
The profile should not become a general-purpose settings page.
________________________________________
38. Marketplace Placeholder
The Marketplace feature is outside the MVP.
If the icon is displayed in the MVP, tapping it should not create a confusing or broken experience.
Possible MVP behaviour:
Marketplace coming soon
The screen should clearly communicate that the feature is not yet available.
________________________________________
39. Empty States
Empty states should be helpful rather than technical.
Example:
No cylinders yet
Add your first cylinder to start tracking your estimated gas level.
Primary action:
Add Cylinder
Avoid messages such as:
NULL DATA
or
DATABASE EMPTY
________________________________________
40. Error States
Errors should be written for ordinary users.
Bad:
SQLiteException: database constraint failed
Good:
Something went wrong
We couldn't save your cylinder. Please try again.
Technical errors should be logged for developers but not exposed to users.
________________________________________
41. Loading States
The application should minimise loading screens because the core system is offline.
Where loading is required:
•	Use subtle progress indicators
•	Avoid long splash animations
•	Avoid unnecessary loading screens
The application should feel fast.
________________________________________
42. Notification Visual Hierarchy
25%
Tone:
Informational warning.
Example:
Gas level is getting low
15%
Tone:
Caution.
Example:
Gas level is low
5%
Tone:
Urgent.
Example:
Gas critically low
The visual intensity should increase with depletion.
________________________________________
43. Accessibility
The application should be usable by people with varying levels of visual and technical ability.
Requirements:
•	Sufficient text contrast
•	Readable font sizes
•	Clear labels
•	Large enough touch targets
•	Do not rely on colour alone
•	Clear selected/unselected states
•	Simple language
•	Consistent navigation
The percentage should always accompany the colour and graphic state.
For example, do not communicate 5% only by turning the cylinder red.
Display:
5%
and:
Critically low
as well.
________________________________________
44. Touch Targets
Interactive elements should provide comfortable touch areas.
Small text or icons should not require precision tapping.
This is particularly important for the target audience.
Buttons, checkboxes and navigation items should have generous interactive areas while keeping the visual design compact.
________________________________________
45. Language
The initial MVP should use simple English.
Avoid unnecessary technical terminology.
Instead of:
Estimated LPG consumption coefficient
Use:
Estimated gas usage
Instead of:
Configure consumption parameters
Use:
Set your usual cooking time
The application should sound like a helpful household tool.
________________________________________
46. Microcopy
Microcopy should be:
•	Short
•	Direct
•	Friendly
•	Informative
Examples:
How much do you normally cook?
Enter the usual time in minutes.
Your gas level is estimated from your normal usage.
You're running low.
Avoid corporate or technical language.
________________________________________
47. Animation Principles
Animations should communicate changes.
Good uses:
•	Cylinder liquid depletion
•	Screen transitions
•	Selection feedback
•	Notification appearance
Avoid:
•	Constant motion
•	Decorative animations
•	Long transitions
•	Excessive bouncing
•	Distracting effects
The gas cylinder animation is the application's primary animation.
________________________________________
48. Responsive Design
The application must work across common Android screen sizes.
The interface should adapt to:
•	Small phones
•	Standard phones
•	Large phones
•	Different screen aspect ratios
Avoid hardcoding UI elements to a specific screen size.
________________________________________
49. Design Consistency
The following must remain consistent across all screens:
•	Colours
•	Typography
•	Border radius
•	Button styling
•	Icon style
•	Spacing
•	Input styling
•	Navigation
•	Error messaging
•	Selection states
A user should immediately recognise that every screen belongs to the same application.
________________________________________
50. Design Do's
Do
•	Keep screens simple.
•	Use clear headings.
•	Use navy for primary actions.
•	Use gold for normal gas-level visualisation.
•	Make the gas percentage prominent.
•	Use clear warnings.
•	Keep navigation shallow.
•	Give users obvious next actions.
•	Use consistent spacing.
•	Make inputs easy to understand.
•	Prioritise readability.
________________________________________
51. Design Don'ts
Don't
•	Overload screens with information.
•	Use complicated terminology.
•	Use excessive colours.
•	Use large decorative icons.
•	Use heavy shadows.
•	Use excessive animations.
•	Hide important functions in menus.
•	Make buttons difficult to find.
•	Require users to understand the underlying calculation.
•	Make the application look like an engineering dashboard.
________________________________________
52. Visual Design Summary
The application's visual identity can be summarised as:
White-dominant minimalist interface + Navy structure + Gold LPG indicator + restrained warning colours.
The dashboard should feel calm when the cylinder is healthy and progressively more urgent as the estimated gas level decreases.
The most important visual relationship is:
Percentage → Cylinder Fill → Remaining Time
These three elements should communicate the same underlying information.
________________________________________
53. Core Design Principle
Everything in the interface should answer one question:
"What does my gas situation look like right now?"
The user should open the application and immediately understand:
73%
Gas remaining
Approximately 13 days
without needing to navigate through menus, interpret technical information or perform calculations themselves.
That simplicity is the defining characteristic of the MVP's design.

