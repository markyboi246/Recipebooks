# BalancedBite - Recipe & Meal Planning App

A comprehensive Flutter mobile application that helps users browse recipes, plan their meals for the week, and generate grocery lists. The app promotes a balanced and healthy lifestyle by making meal planning accessible and easy.

## Features

### Core Features

1. **Recipe Database**
   - Browse 10+ sample recipes with high-quality images
   - View detailed ingredients and step-by-step instructions
   - See nutritional information (calories, protein, carbs, fat)
   - Check prep time, cook time, servings, and difficulty level
   - View ratings and reviews

2. **Dietary Filters**
   - Filter recipes by dietary categories:
     - Carnivore (meat-based recipes)
     - Vegan (plant-based, no animal products)
     - Gluten-Free (no wheat, barley, rye)
     - All recipes
   - Search functionality to find recipes by name or description

3. **Meal Planner**
   - 7-day weekly calendar view
   - Assign recipes to breakfast, lunch, dinner, and snacks
   - Navigate between weeks (previous/next/current)
   - Visual indicators for today's date
   - Add or remove meals easily
   - View recipe details directly from meal plan

4. **Grocery List Generator**
   - Automatically compile ingredients from weekly meal plans
   - Categorized by food type (Proteins, Produce, Grains, Dairy, Pantry, Other)
   - Check off items while shopping
   - Add custom items manually
   - Clear checked items or entire list
   - Progress tracker shows completion percentage

5. **Saved Favorites**
   - One-tap save to favorites with heart animation
   - Grid view of all favorite recipes
   - Quick access from home screen
   - Persistent storage using SQLite

6. **Local Storage**
   - SQLite database for offline access
   - Stores favorites, meal plans, and grocery lists
   - Data persists between app sessions
   - No internet required after initial load

### Additional Features

- **Dark Mode Support**: Automatic theme switching based on system preferences
- **Smooth Animations**: Staggered list entry, hero transitions, favorite animations
- **Responsive Design**: Works on phones and tablets
- **Material Design 3**: Modern UI following Flutter's latest design guidelines

## Technology Stack

- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Local Database**: SQLite (via sqflite package)
- **Packages**: provider, sqflite, path_provider, cached_network_image, shimmer, intl, uuid

## Installation & Setup

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Xcode (for iOS) or Android Studio (for Android)
- iOS Simulator or Android Emulator

### Steps

1. **Navigate to project directory**:
   ```bash
   cd /Users/marcuspham/Desktop/mobileapp/project1
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

## Usage Guide

### Browsing Recipes
- Tap on recipe cards to view details
- Use search icon to find specific recipes
- Filter by dietary category
- Tap heart icon to add/remove favorites

### Planning Meals
- Tap "Plan" on home screen
- Navigate weeks using arrow buttons
- Tap "+" to add recipes to meal slots
- View or remove meals using icons

### Generating Grocery List
- Add recipes to meal planner
- Tap shopping cart icon in Meal Planner
- Check off items as you shop
- Add custom items using "+" button

## Project Structure

```
lib/
├── config/          # Theme configuration
├── models/          # Data models
├── providers/       # State management
├── screens/         # UI screens
├── services/        # Database operations
├── utils/           # Sample data
└── main.dart        # App entry point
```

## Documentation

For complete design documentation, see [PROPOSAL_AND_DESIGN_PLAN.md](PROPOSAL_AND_DESIGN_PLAN.md)

## Testing

```bash
flutter analyze  # Check code quality
flutter test     # Run tests
```



Presentation Link: https://www.youtube.com/watch?v=rmBQ0LDlDfY

## App Version

**Version**: 1.0.0
**Flutter**: 3.9.2
**Last Updated**: January 2025
