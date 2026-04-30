import random
from tkinter import messagebox

class RockPaperScissors:
    def __init__(self):
        self.choices = ["rock", "paper", "scissors"]
        self.score = 0
        self.lives = 5

    def play_round(self, user_choice):
        if user_choice not in self.choices:
            return "Invalid choice. Please choose 'rock', 'paper', or 'scissors'."

        computer_choice = random.choice(self.choices)
        result = self.determine_winner(user_choice, computer_choice)

        if result == "win":
            self.score += 2
            return f"You won this round! Computer chose: {computer_choice}. Your score: {self.score}"
        elif result == "lose":
            self.lives -= 1
            if self.score > 0:
                self.score -= 1
            return f"You lost this round. Computer chose: {computer_choice}. Lives left: {self.lives}. Your score: {self.score}"
        else:
            return f"It's a draw! Computer chose: {computer_choice}. Your score: {self.score}"

    def determine_winner(self, user_choice, computer_choice):
        if user_choice == computer_choice:
            return "draw"
        elif (user_choice == "rock" and computer_choice == "scissors") or \
             (user_choice == "paper" and computer_choice == "rock") or \
             (user_choice == "scissors" and computer_choice == "paper"):
            return "win"
        else:
            return "lose"

    def is_game_over(self):
        return self.lives <= 0

    def reset_game(self):
        self.score = 0
        self.lives = 5