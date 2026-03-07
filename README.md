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
git clone https://github.com/pal3dreamer/FinSphere.git
cd FinSphere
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


## Screenshots
<div align="center">
<img width="45%" alt="Screenshot_1772705632" src="https://github.com/user-attachments/assets/a8b2e705-15df-49f9-8cae-45b572588c8b" />
<img width="45%" alt="Screenshot_1772705645" src="https://github.com/user-attachments/assets/6b9841c1-8e24-4ad7-b8c9-9392fef089c7" />
  </div>
 <div align="center"> 
<img width="45%" alt="Screenshot_1772705650" src="https://github.com/user-attachments/assets/80ee044f-80c1-4bf3-8051-08fe14102f55" />
<img width="45%" alt="Screenshot_1772705655" src="https://github.com/user-attachments/assets/c1ba1008-05fd-4aa9-9718-d7a450bb1bda" />
</div>
<div align="center">
  <img width="45%" alt="Screenshot_1772705658" src="https://github.com/user-attachments/assets/2c6579c9-4890-4448-9d85-246a3578425d" />
</div>

