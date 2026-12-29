# Autism Support Companion (MobileAPP) — Software Requirements Specification

- **Version:** 1.0
- **Institution:** Virtual University
- **Group ID:** S2402DB32B
- **Supervisor Name:** Abdullah Qamar
- **Authors:** BC200406995, BC200406027

---

## Revision History

| Date | Version | Description | Authors |
| --- | --- | --- | --- |
| 14/05/2024 | 1.0 | The Autism Support Companion App provides a comprehensive tool for individuals on the autism spectrum, their caregivers, and therapists. It features user registration, customizable profiles, sensory support, communication aids, task management, social skills training, and emotional regulation exercises. The project includes a user-friendly app, detailed documentation, secure backend infrastructure, and a robust maintenance plan. The app aims to enhance the quality of life for individuals with autism and support their caregivers and therapists. | BC200406995, BC200406027 |

---

## Table of Contents
1. [Scope of Project](#1-scope-of-project)
2. [Functional and Non-Functional Requirements](#2-functional-and-non-functional-requirements)
3. [Use Case Diagram](#3-use-case-diagram)
4. [Use Case Scenarios](#4-use-case-scenarios)
5. [Adopted Methodology](#5-adopted-methodology)
6. [Work Plan](#6-work-plan)

---

## 1. Scope of Project

The Autism Support Companion App is designed to provide a comprehensive digital tool tailored to the unique needs of individuals on the autism spectrum, their caregivers, and therapists. This app includes features for managing daily tasks, enhancing communication, regulating emotions, and developing social skills. The project encompasses the development of a user-friendly, personalized platform that can be accessed via Android devices, with functionalities that cater to both home and therapeutic environments.

### Why Started This Project
The project was initiated to address the challenges faced by individuals with autism in managing daily tasks, communication, and emotional regulation. With an increasing number of working caregivers and the complexities involved in autism care, there is a pressing need for a reliable digital tool to assist in these areas. This app aims to enhance the quality of life for individuals with autism by providing supportive features that cater to their specific needs, helping them achieve greater independence and better manage their day-to-day activities.

### Key Objectives, Timeline, and Cost

#### Objectives
The primary objectives of this project are:
- Develop a user-friendly interface tailored to individuals with autism.
- Integrate features for task management, communication, emotional regulation, and social skills development.
- Ensure accessibility features are included for diverse user needs.
- Provide customization options to cater to individual preferences and sensitivities.
- Offer support for caregivers and therapists in managing and tracking progress.

#### Timeline
- **Phase 1 (Month 1–2):** Requirements gathering, user research, and initial design.
- **Phase 2 (Month 3–5):** Development of core features (User Registration, Login, User Profiles, Sensory Support, and Communication Tools).
- **Phase 3 (Month 6–7):** Development of advanced features (Task Management, Social Skills Training, Emotional Regulation, and Accessibility).
- **Phase 4 (Month 8–10):** Testing, feedback collection, and final adjustments.
- **Phase 5 (Month 11–12):** Deployment and post-launch support.

#### Cost (Time)
- Estimated time cost for development: **6 months**
- Testing and quality assurance: **2 months**
- Total estimated time cost for the project: **8 months**

#### Final Deliverable
The final deliverable for the Autism Support Companion App project includes a comprehensive Android application designed to assist individuals on the autism spectrum, their caregivers, and therapists. The app features user registration, secure login, customizable profiles, sensory support tools, communication aids, task management, social skills training, emotional regulation exercises, and accessibility options. Additionally, the project provides a user guide, developer documentation, backend infrastructure, and a secure database. Comprehensive testing reports, a marketing and deployment plan, and a maintenance strategy ensure the app's effectiveness and longevity.

---

## 2. Functional and Non-Functional Requirements

### Functional Requirements
- Users can create an account by providing essential information (name, email, password, Picture).
- Consider the user did not register itself; parent or guardian registers on user behalf.
- Registered users can log in securely using their credentials (click on picture, icon, etc.).
- Users can create and update their profiles with relevant personal details.
- Profile data should include preferences, sensitivities, and communication needs.
- Provide tools and resources to assist with sensory regulation, such as calming exercises and sensory-friendly content.
- **Communication Tools:** Include features for augmentative and alternative communication (AAC) methods. Offer customizable communication boards and visual supports.
- Implement task scheduling and reminders to aid in daily routines and time management.
- Offer interactive modules and activities for practicing social skills and emotional understanding.
- Provide virtual scenarios for social interaction practice.
- **Emotional Regulation:** Include techniques and exercises for managing emotions and stress.
- Design the app with accessibility features for users with diverse needs.
- Provide options for font size adjustment, color contrast, and text-to-speech capabilities.

### Non-Functional Requirements

1. **Performance:**
   - The application should load quickly and respond to user interactions promptly, ensuring a smooth user experience.
   - Response times for inventory updates and recipe suggestions should be minimal to enhance efficiency.
2. **Usability:**
   - The user interface should be intuitive and user-friendly, with clear navigation and instructions.
   - Accessibility features should be implemented to accommodate users with disabilities.
3. **Reliability:**
   - The application should be stable and reliable, minimizing downtime and system failures.
   - Data integrity and security measures should be in place to prevent loss or unauthorized access to user information.
4. **Security:**
   - User data should be encrypted and securely stored to protect against unauthorized access or data breaches.
   - Authentication mechanisms should be robust to prevent unauthorized access to user accounts.
5. **Compatibility:**
   - The application should be compatible with a wide range of Android devices and screen sizes.
   - Compatibility testing should be conducted to ensure the application functions correctly across different devices and operating system versions.
6. **Scalability:**
   - The application architecture should be designed to accommodate future growth and increasing user demand.
   - Backend infrastructure should be scalable to handle larger user bases and increased data volumes.
7. **Maintainability:**
   - The code base should be well-structured and documented to facilitate easy maintenance and updates.
   - Version control systems should be used to track changes and manage code collaboration effectively.
8. **Performance Efficiency:**
   - The application should optimize resource usage, such as CPU, memory, and network bandwidth, to minimize battery consumption and data usage.
   - Caching mechanisms should be implemented to reduce the need for frequent data retrieval and improve performance.
9. **Error Handling:**
   - The application should gracefully handle errors and exceptions, providing informative error messages to users when problems occur.
   - Logging and monitoring systems should be in place to track errors and diagnose issues for timely resolution.
10. **Localization and Internationalization:**
    - The application should support multiple languages and cultural preferences to cater to a diverse user base.
    - Date, time, and currency formats should be localized based on the user's preferences and location.

---

## 3. Use Case Diagram

**Actor:** User

**System:** Autism Support Companion (MobileAPP)

Use cases available to the User:
1. Register
2. Login
3. Manage Profile
4. Sensory Support
5. Communication Tools
6. Task Management
7. Social Skills Training
8. Emotional Regulation
9. Accessibility Settings
10. Logout

---

## 4. Use Case Scenarios

### UC-01: User Registration
- **Description:** The user should be able to register in the mobile app by entering username, email, password, contact number, and address.
- **Pre-Conditions:** The user is not registered in the system.
- **Actions:**
  1. Open the mobile app.
  2. Navigate to the registration page.
  3. Enter valid registration details including username, email, password, contact number, and address.
  4. Submit the registration form.
- **Exceptions:**
  1. If any of the required fields are missing or invalid, show an error message.
  2. If the provided email is already registered, inform the user to use a different email.
- **Post-Conditions:** The user is successfully registered in the application.
- **Alternative Paths:**
  1. If the user forgets the password, provide a "Forgot Password" link to reset the password.
- **Author:** BC200406995, BC200406027

### UC-02: User Login
- **Description:** Users can log in to the mobile app by providing their username and password.
- **Pre-Conditions:** The user is registered in the system.
- **Actions:**
  1. Open the mobile app.
  2. Navigate to the login page.
  3. Enter valid login credentials (username and password).
  4. Submit the login form.
- **Exceptions:**
  1. If the entered credentials are incorrect, show an error message.
  2. If the account is not yet verified, prompt the user to verify their email.
- **Post-Conditions:** The user successfully logs in to the application.
- **Alternative Paths:**
  1. If the user is facing login issues, provide a "Contact Support" option for assistance.
- **Author:** BC200406995, BC200406027

### UC-03: Manage Profile
- **Description:** This use case is about users to create and update their profiles with personal details, preferences, sensitivities, and communication needs.
- **Pre-Conditions:** User must be logged in.
- **Actions:**
  1. User navigates to the profile section.
  2. Views current profile details.
  3. Updates profile information as needed.
  4. Saves changes.
- **Exceptions:** If any entered data is invalid, the system prompts the user to correct it.
- **Post-Conditions:** User will successfully manage the profile.
- **Alternative Paths:** If the user prefers not to use the speaking interface, provide an option to switch to the text interface.
- **Author:** BC200406995, BC200406027

### UC-04: Sensory Support
- **Description:** This use case allows the user to add, update, and view existing items in the inventory.
- **Pre-Conditions:** User is logged in.
- **Actions:**
  1. User selects the sensory support section.
  2. Views and selects from available tools and resources.
  3. Engages with chosen sensory regulation tool or content.
- **Exceptions:** If the selected tool/resource fails to load, the system displays an error message.
- **Post-Conditions:** User engages with sensory support resources.
- **Alternative Paths:** N/A
- **Author:** BC200406995, BC200406027

### UC-05: Communication Tools
- **Description:** Includes features for augmentative and alternative communication (AAC) methods, customizable communication boards, and visual supports.
- **Pre-Conditions:** User must be logged in.
- **Actions:**
  1. User navigates to the communication tools section.
  2. Selects a communication method or board.
  3. Customizes communication tools as needed.
  4. Uses the communication tool.
- **Exceptions:** If the tool fails to load, the system displays an error message.
- **Post-Conditions:** User successfully uses communication tools.
- **Alternative Paths:** N/A
- **Author:** BC200406995, BC200406027

### UC-06: Task Management
- **Description:** Implements task scheduling and reminders to aid in daily routines and time management.
- **Pre-Conditions:** User must be logged in.
- **Actions:**
  1. User navigates to the task management section.
  2. Creates or updates tasks and schedules.
  3. Sets reminders for tasks.
  4. Views upcoming tasks and reminders.
- **Exceptions:** If a task or reminder is invalid, the system prompts the user to correct it.
- **Post-Conditions:** Tasks and reminders are scheduled and viewable.
- **Alternative Paths:** N/A
- **Author:** BC200406995, BC200406027

### UC-07: Social Skills Training
- **Description:** Offers interactive modules and activities for practicing social skills and emotional understanding, including virtual scenarios for social interaction practice.
- **Pre-Conditions:** User must be logged in.
- **Actions:**
  1. User selects the social skills training section.
  2. Chooses a module or activity.
  3. Engages with the interactive content.
- **Exceptions:** If the module or activity fails to load, the system displays an error message.
- **Post-Conditions:** User completes the chosen social skills training activity.
- **Alternative Paths:** N/A
- **Author:** BC200406995, BC200406027

### UC-08: Emotional Regulation
- **Description:** Includes techniques and exercises for managing emotions and stress.
- **Pre-Conditions:** User is logged in, recipes are stored.
- **Actions:**
  1. User navigates to the emotional regulation section.
  2. Selects a technique or exercise.
  3. Engages with the chosen technique or exercise.
- **Exceptions:** If the technique or exercise fails to load, the system displays an error message.
- **Post-Conditions:** User completes the emotional regulation activity.
- **Alternative Paths:** N/A
- **Author:** BC200406995, BC200406027

### UC-09: Accessibility Settings
- **Description:** Allows users to adjust accessibility features such as font size, color contrast, and text-to-speech capabilities.
- **Pre-Conditions:** User must be logged in.
- **Actions:**
  1. User navigates to the accessibility settings section.
  2. Adjusts settings according to their preferences.
  3. Saves changes.
- **Exceptions:** If the adjustments are invalid or fail to save, the system prompts the user to correct them.
- **Post-Conditions:** Accessibility settings are updated and applied.
- **Alternative Paths:** N/A
- **Author:** BC200406995, BC200406027

### UC-10: Logout
- **Description:** In this user will logout from an application and will terminate their current session.
- **Pre-Conditions:**
  1. User must login into the application.
  2. The application provides functionality to logout.
- **Actions:**
  1. User will navigates to the account settings in the application and select the logout option.
  2. Application prompts them with a confirmation message to ensure their intent to logout.
- **Exceptions:** If there are unsaved changes or active processes, prompt the user to confirm logout.
- **Post-Conditions:** User will successfully logout from the application.
- **Alternative Paths:** Provide a "Remember Me" option during login for users who want to stay logged in across sessions.
- **Author:** BC200406995, BC200406027

---

## 5. Adopted Methodology

The adopted methodology for this project is the **VU Process Model**, which is a combination of the **Waterfall** and **Spiral** models.

### VU Process Model
The VU Process Model is proposed by Virtual University of Pakistan as a combination of the Waterfall and Spiral models in software development. It acts as an extended version of the classic waterfall software development lifecycle methodology.

Reasons for choosing this methodology:
- Sequenced model
- Easy to understand
- Each phase is specific and deliverable
- Phases are completed and processed one at a time
- Avoidance of risk is enhanced
- Additional functionality can be asked later

**Four Quadrants of the VU Process Model:**
1. **Planning:** Requirement — Software requirement specification and work plan
2. **Risk Analysis:** Analysis — Cost effectiveness with minimum risk
3. **Development:** Design, Coding, Testing
4. **Client Evaluation:** Acceptance — Project delivery with quality, otherwise recycle again for further evaluation

### Waterfall Model
Linear-sequential life cycle model where each phase must be completed before the next begins without overlap:
1. Requirement Analysis
2. System Design
3. Implementation
4. Testing
5. Deployment
6. Maintenance

### Spiral Model
Combines iterative development with systematic, controlled aspects of the waterfall model, passing repeatedly through four phases (spirals):
1. Identification
2. Design
3. Construct or Build
4. Evaluation and Risk Analysis

---

## 6. Work Plan

| ID | Task Name | Duration | Start | Finish |
| --- | --- | --- | --- | --- |
| 1 | **Project Time** | **139 days** | **Mon 4/29/24** | **Fri 11/1/24** |
| 2 | **SRS Documents** | **19 days** | **Mon 4/29/24** | **Mon 5/20/24** |
| 3 | Scope of the Project | 2 days | Mon 4/29/24 | Tue 4/30/24 |
| 4 | Function requirements | 3 days | Wed 5/1/24 | Fri 5/3/24 |
| 5 | Non Function requirements | 3 days | Sat 5/4/24 | Tue 5/7/24 |
| 6 | Use Case Diagram | 3 days | Wed 5/8/24 | Fri 5/10/24 |
| 7 | Usage Scenarios | 3 days | Sat 5/11/24 | Tue 5/14/24 |
| 8 | Adopted methodology | 3 days | Wed 5/15/24 | Fri 5/17/24 |
| 9 | Work Plan | 2 days | Sat 5/18/24 | Mon 5/20/24 |
| 10 | **Design Document** | **39 days** | **Tue 5/21/24** | **Thu 7/11/24** |
| 11 | Introduction of Design Document | 4 days | Tue 5/21/24 | Fri 5/24/24 |
| 12 | E.R.D Diagram | 6 days | Mon 5/27/24 | Mon 6/3/24 |
| 13 | Sequence Diagram | 3 days | Tue 6/4/24 | Thu 6/6/24 |
| 14 | Architecture Design Diagram | 6 days | Fri 6/7/24 | Fri 6/14/24 |
| 15 | Class Diagram | 7 days | Mon 6/17/24 | Tue 6/25/24 |
| 16 | Database Diagram | 3 days | Thu 6/27/24 | Sun 6/30/24 |
| 17 | Interface Diagram | 4 days | Mon 7/1/24 | Thu 7/4/24 |
| 18 | Test Case | 5 days | Fri 7/5/24 | Thu 7/11/24 |
| 19 | **Prototype Phase** | **27 days** | **Fri 7/12/24** | **Mon 8/19/24** |
| 20 | **Final Deliverable** | **54 days** | **Tue 8/20/24** | **Fri 11/1/24** |
| 21 | Coding | 38 days | Tue 8/20/24 | Thu 10/10/24 |
| 22 | Final Report | 8 days | Fri 10/11/24 | Tue 10/22/24 |
| 23 | Final Presentation Report | 8 days | Wed 10/23/24 | Fri 11/1/24 |
hello world