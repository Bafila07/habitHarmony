<div align="center">

# 🌱 Habit Harmony

### Helping parents build positive, meaningful habits in children aged 6–12, together.

![Platform](https://img.shields.io/badge/platform-iOS%2026.2%2B-black?logo=apple)
![Swift](https://img.shields.io/badge/Swift-UIKit-F05138?logo=swift&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)
![AI](https://img.shields.io/badge/AI-On--device%20Apple%20Foundation%20Models-6E56CF)

<!-- Add a banner or app icon here: <img src="docs/banner.png" width="700"> -->

</div>

---

## 📖 Table of Contents
- [The Problem](#-the-problem)
- [Our Insight](#-our-insight)
- [The Solution](#-the-solution)
- [The Four Habit Phases](#-the-four-habit-phases)
- [Collaborative Activities](#-collaborative-activities)
- [AI Parenting Insights](#-ai-parenting-insights)
- [Features at a Glance](#-features-at-a-glance)
- [Screenshots](#%EF%B8%8F-screenshots)
- [Our Process](#-our-process)
- [Tech Stack](#%EF%B8%8F-tech-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Roadmap](#%EF%B8%8F-roadmap)
- [Team](#-team)

---

## 🎯 The Problem

Parents today find it increasingly difficult to instil **positive and meaningful habits** in children aged **6 to 12**, the years when lifelong routines and values take shape.

Through user research we found three main reasons:

| | Challenge | Impact on the child |
|---|---|---|
| 🏠 | **Changing family structures** (nuclear families) | Fewer adults around to model and reinforce habits |
| 💼 | **Both parents working** | Less time for consistent guidance and follow-up |
| 📱 | **Digital distractions** | Screens compete with routines, reading and play |

<!-- Add research evidence: e.g. "We interviewed N parents and surveyed M families…" -->

---

## 💡 Our Insight

Our research showed that children don't learn habits in just one way:

1. **Through routines:** small, repeated daily actions build structure and discipline.
2. **Through imitation, observation and bonding:** children copy the people closest to them and learn best when they *do things together*.

Most habit apps cover only the first. **Habit Harmony is built around both.**

---

## ✨ The Solution

Habit Harmony is an iOS app that gives parents three tools:

| 🪜 **Structured Habit Journey** | 🤝 **Collaborative Activities** | 🧠 **AI Parenting Insights** |
|---|---|---|
| 40 curated habits across four developmental phases, from basic routines to academic discipline. | 23 guided parent–child activities that teach through shared experience and strengthen the bond. | On-device AI that gives parents an overview of their child's progress and practical guidance. |

---

## 🪜 The Four Habit Phases

Habits are grouped into four phases, so children build skills step by step.

| Phase | Goal | Example habits |
|---|---|---|
| 🌱 **Foundational** | Build basic daily routines and self-care | Brush Teeth, Make Bed, Drink Water, Sleep on Time, Wash Hands |
| 🌿 **Growth** | Spark curiosity, creativity and self-expression | Daily Reading, Write Journal, Storytelling, Learn Something New, Ask Questions |
| 🌳 **Responsibility** | Develop accountability, gratitude and independence | Help Parents, Clean Room, Pack School Bag, Follow Instructions, Manage Time |
| 📚 **Academics** | Build basic academic discipline and thinking skills | Math Practice, Learn New Words, Solve Puzzles, Revise Daily, Self Study |

Every habit comes with guidance written for parents:

- **Description:** what the habit is
- **Traits it builds:** e.g. *Discipline*, *Order*, *Consistency*, each with a weighting
- **Why it matters:** the developmental benefit
- **If ignored:** what can happen without it
- **Parent tips:** practical ways to encourage it
- **Motivation line:** a short line to share with the child

Completed habits go to the parent for **approval**, which keeps the parent involved in every win.

---

## 🤝 Collaborative Activities

Children learn by watching and doing things with the people they love. Habit Harmony includes **23 guided activities** for parents and children to do together, such as:

> 🫙 Gratitude Jar · 🧪 Kitchen Science Lab · 💬 Feelings Check-In · 🎯 Target Practice · 🧸 Special Playtime · 🌿 Nature Hunt · 🪨 Story Stones

Each activity includes:
- ⏱️ Duration and 👶 suggested age
- 🧰 Materials needed
- 🪜 Step-by-step instructions with illustrations
- 🌟 Benefits for the child

Parents can also **create their own activities** and save photos of the moments to a **scrapbook of memories**.

---

## 🧠 AI Parenting Insights

Habit Harmony uses **Apple's Foundation Models framework**, so the AI runs **entirely on the device**.

- 🔒 **Private by design:** the child's data isn't sent to a cloud AI service.
- 📊 Gives parents an **overview of their child's habits and progress**, with practical suggestions.
- 🛟 **Works on every device:** if Apple Intelligence is unavailable or turned off, the app shows built-in parenting guidance instead.

> ⚠️ AI insights offer general guidance and are not a substitute for professional advice.

---

## 📱 Features at a Glance

| Tab | What parents can do |
|---|---|
| 🏠 **Home** | See today's habits, approve completed ones, keep a calendar journal, capture memories, start from habit templates |
| 📈 **Progress** | Track completion with progress rings, see trait charts and per-habit details |
| 🤝 **Collab** | Browse and do collaborative activities, create custom ones, build a scrapbook |
| 🎁 **Rewards** | Browse a curated list of reward ideas to celebrate the child's effort, with no points or scores |
| 👤 **Profile** | Manage parent and child details |

Accounts are secured with **Firebase Authentication**, and habits, logs and memories **sync to the cloud** with Cloud Firestore.

---

## 🖼️ Screenshots

| Home | Habit Phases | Collaborative | Progress | AI Parenting Chat |
|---|---|---|---|---|
| <img src="docs/screenshots/home.png" width="160"> | <img src="docs/screenshots/phases.png" width="160"> | <img src="docs/screenshots/collab.png" width="160"> | <img src="docs/screenshots/progress.png" width="160"> | <img src="docs/screenshots/ai.png" width="160"> |

---

## 🔍 Our Process

```
Discover  →  Define  →  Ideate  →  Prototype  →  Build  →  Test
```

1. **User research:** spoke with parents about their daily struggles <!-- add methods & numbers -->
2. **Problem identification:** narrowed the focus to habit-building for ages 6–12
3. **Ideation:** found that learning happens through both routines *and* bonding
4. **Design:** created the four-phase habit model and collaborative activities <!-- link Figma -->
5. **Build and iterate:** developed the iOS app and refined it from feedback

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift |
| UI | UIKit, Storyboards and XIBs |
| Authentication | Firebase Authentication |
| Cloud database | Cloud Firestore |
| Local storage | SQLite, local files |
| Charts | DGCharts |
| On-device AI | Apple Foundation Models (Apple Intelligence) |
| Camera | AVFoundation |
| Dependencies | Swift Package Manager |

---

## 📂 Project Structure

```
Habit Building App/
├── Add Habit/            # Habit library, phases, scheduling, habit details
├── Home Tab/             # Today view, calendar journal, memories, rewards, templates
├── Collaborative/        # Parent–child activities, steps, scrapbook
├── progress/             # Progress rings, trait charts, habit details
├── Foundational Model/   # On-device AI parenting insights
├── Login/                # Onboarding, authentication, profile, Firestore sync
├── models /              # Data models + habits.json & collaborative_activities.json
└── Assets.xcassets/      # Illustrations and app assets
```

---

## 🚀 Getting Started

### Requirements
- **Xcode 26.2** or later
- **iOS 26.2** or later (simulator or device)
- For AI insights: an **Apple Intelligence–enabled** device (the app falls back to built-in guidance otherwise)

### Run the app
```bash
git clone https://github.com/Bafila07/habitHarmony.git
cd habitHarmony
open "Habit Building App.xcodeproj"
```
1. Wait for Xcode to fetch the Swift packages.
2. Select a simulator or device running iOS 26.2+.
3. Press **⌘R** to build and run.

> **Using your own Firebase project?** Replace `Habit Building App/GoogleService-Info.plist` with the one from your Firebase console, and enable **Email/Password** sign-in and **Cloud Firestore**.

---

## 🗺️ Roadmap

- [ ] Habit reminders with notifications
- [ ] Support for multiple child profiles
- [ ] Password reset via Firebase email link
- [ ] Unit and UI tests
- [ ] Weekly progress summaries for parents

---

## 👥 Team

<div align="center">

| Team Members |
|:---:|
| Aakash Singh Ranswal |
| Priyanshu Bafila |
| Nandini Khandelwal |
| Vansh Jaiswal |

</div>

---

<div align="center">

Made with 💚 for parents and the little humans they're raising.

</div>
