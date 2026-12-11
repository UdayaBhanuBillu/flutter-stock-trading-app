# Flutter Stock Trading App

A stock trading application developed using Flutter and Dart. This app allows users to monitor stock prices, manage watchlists, buy and sell stocks, and track their portfolio holdings.

## Features

### 1. Live Stock Prices
- Displays 10 different stocks.
- Shows Last Traded Price (LTP), price change, and percentage change.
- Updates stock prices dynamically.
- Uses color indicators to show price movements.

### 2. Watchlist Management
- Create multiple watchlists.
- Add and remove stocks.
- Rename and delete watchlists.
- Reorder stocks using drag and drop.
- Saves watchlist data using SharedPreferences.

### 3. Buy and Sell Stocks
- Buy and sell stocks at the current market price.
- Enter stock quantity.
- View estimated order amount.
- Validates wallet balance and available shares.
- Displays order confirmation after a successful transaction.

### 4. Portfolio / Holdings
- Displays purchased stocks.
- Shows stock quantity and average purchase price.
- Displays current market price.
- Calculates profit and loss.
- Supports sorting by P&L, stock symbol, and current value.

## Technologies Used

- **Flutter** – UI development
- **Dart** – Programming language
- **ValueNotifier & ValueListenable** – Reactive state updates
- **SharedPreferences** – Local data storage

## Getting Started

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/UdayaBhanuBillu/flutter-stock-trading-app.git
   ```

2. Open the project folder:

   ```bash
   cd flutter-stock-trading-app
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```

## Project Structure

```text
lib/
  ├── main.dart
  ├── models/
  ├── services/
  ├── screens/
  └── widgets/

assets/
test/
pubspec.yaml
README.md
```

*The folder structure above is a general overview; actual folders may vary.*

## Demo Video

[Add your application demo video link here]

## GitHub Repository

https://github.com/UdayaBhanuBillu/flutter-stock-trading-app

## Disclaimer

This application is developed for educational and demonstration purposes only. It does not perform real stock market trading.
