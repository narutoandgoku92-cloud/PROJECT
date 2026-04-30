# Number Guessing Game GUI

This project is a graphical user interface (GUI) application for a number guessing game, along with other classic games like Rock Paper Scissors and Hangman. The application allows users to register, log in, and play games while keeping track of their scores.

## Project Structure

```
number-guessing-gui
├── src
│   ├── app.py                # Main entry point of the application
│   ├── auth.py               # Handles user authentication
│   ├── utils.py              # Utility functions for the application
│   ├── ui
│   │   ├── main_window.py     # Main window layout and widgets
│   │   ├── login_dialog.py     # User login dialog
│   │   └── register_dialog.py  # User registration dialog
│   └── games
│       ├── __init__.py        # Initializes the games package
│       ├── number_guessing.py  # Logic for the number guessing game
│       ├── rock_paper_scissors.py # Logic for Rock Paper Scissors
│       └── hangman.py         # Logic for the hangman game
├── users.json                 # Stores user credentials
├── requirements.txt           # Lists project dependencies
├── .gitignore                 # Specifies files to ignore by Git
└── README.md                  # Documentation for the project
```

## Setup Instructions

1. **Clone the repository**:
   ```
   git clone <repository-url>
   cd number-guessing-gui
   ```

2. **Install dependencies**:
   Use the `requirements.txt` file to install the necessary packages. You can do this using pip:
   ```
   pip install -r requirements.txt
   ```

3. **Run the application**:
   Execute the main application file:
   ```
   python src/app.py
   ```

## Usage Guidelines

- **Register**: New users can create an account by entering a username and password in the registration dialog.
- **Login**: Existing users can log in using their credentials.
- **Play Games**: After logging in, users can select from various games available in the main window.
- **Score Tracking**: The application keeps track of scores for each game played.

## Games Included

- **Number Guessing**: Guess a number between 1 and 10 with limited attempts.
- **Rock Paper Scissors**: Play against the computer in this classic game.
- **Hangman**: Guess the letters of a hidden word before running out of lives.

## Contributing

Contributions are welcome! Please feel free to submit a pull request or open an issue for any suggestions or improvements.