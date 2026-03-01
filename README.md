# Finance Manager

A personal finance management application built with Flutter. Track daily expenses, manage budgets, and analyze spending patterns with an intuitive interface.

## Features

- **Expense Tracking** - Record expenses with titles, amounts, categories, dates, and notes
- **Budget Management** - Set and monitor monthly budgets with spending limits
- **Categories** - Organize expenses into customizable categories
- **Analytics** - Visualize spending patterns with interactive charts
- **Recurring Expenses** - Track recurring payments (daily, weekly, monthly)
- **Data Export** - Export financial data to CSV for external analysis
- **Dark/Light Theme** - Full theme support with system preference detection

## Tech Stack

- **Framework**: Flutter
- **State Management**: Riverpod
- **Local Database**: Hive
- **Charts**: fl_chart

## Getting Started

### Prerequisites

- Flutter SDK 3.10+
- Dart SDK 3.10+

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd finance
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

## Project Structure

```
lib/
├── core/               # Constants, theme, utilities
├── data/               # Data layer (models, repositories impl, datasources)
├── domain/             # Domain layer (entities, repository interfaces)
├── presentation/       # UI layer (pages, widgets, providers)
├── app.dart            # App configuration
└── main.dart           # Entry point
```
