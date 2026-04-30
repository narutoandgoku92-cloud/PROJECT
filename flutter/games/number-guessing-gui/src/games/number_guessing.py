import random
import json
import os

USERS_FILE = os.path.join(os.path.dirname(__file__), "../../users.json")

# Load users from the JSON file
def load_users():
    if os.path.exists(USERS_FILE):
        try:
            with open(USERS_FILE, "r", encoding="utf-8") as f:
                return json.load(f)
        except Exception:
            return {}
    return {}

# Number guessing game logic
class NumberGuessingGame:
    def __init__(self):
        self.lives = 5
        self.score = 0
        self.secret_number = random.randint(1, 10)

    def reset_game(self):
        self.lives = 5
        self.score = 0
        self.secret_number = random.randint(1, 10)

    def guess(self, user_guess):
        if user_guess == self.secret_number:
            self.score += 2
            self.secret_number = random.randint(1, 10)
            return True, self.score
        else:
            self.lives -= 1
            if self.score > 0:
                self.score -= 1
            return False, self.lives

    def is_game_over(self):
        return self.lives <= 0

    def get_score(self):
        return self.score

    def get_lives(self):
        return self.lives

# Function to start the game
def start_game(user_name):
    users = load_users()
    game = NumberGuessingGame()
    print(f"\nWelcome {user_name}! You have {game.get_lives()} lives to guess the number between 1 and 10.")

    while not game.is_game_over():
        guess = input("Enter your guess (or 'quit' to exit): ").strip()
        if guess.lower() == 'quit':
            break
        try:
            guess = int(guess)
            correct, result = game.guess(guess)
            if correct:
                print("Correct guess! Your score is now:", game.get_score())
            else:
                print("Wrong guess. Lives left:", game.get_lives())
        except ValueError:
            print("Please enter a valid number.")

    print(f"Game over! Your final score is {game.get_score()}.")