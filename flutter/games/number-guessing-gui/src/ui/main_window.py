import tkinter as tk
from tkinter import messagebox
from tkinter import ttk
from src.auth import login, register_user
from src.games.number_guessing import guessing_game
from src.games.rock_paper_scissors import rock_paper_scissors
from src.games.hangman import hangman

class MainWindow:
    def __init__(self, master):
        self.master = master
        self.master.title("Number Guessing Game")
        self.master.geometry("400x300")

        self.user_name = None

        self.create_widgets()

    def create_widgets(self):
        self.label = tk.Label(self.master, text="Welcome to the Game!", font=("Arial", 16))
        self.label.pack(pady=20)

        self.login_button = tk.Button(self.master, text="Login", command=self.open_login_dialog)
        self.login_button.pack(pady=5)

        self.register_button = tk.Button(self.master, text="Register", command=self.open_register_dialog)
        self.register_button.pack(pady=5)

        self.game_frame = ttk.Frame(self.master)
        self.game_frame.pack(pady=20)

        self.number_guessing_button = tk.Button(self.game_frame, text="Number Guessing", command=self.start_number_guessing)
        self.rock_paper_scissors_button = tk.Button(self.game_frame, text="Rock Paper Scissors", command=self.start_rock_paper_scissors)
        self.hangman_button = tk.Button(self.game_frame, text="Hangman", command=self.start_hangman)

        self.number_guessing_button.pack(side=tk.LEFT, padx=5)
        self.rock_paper_scissors_button.pack(side=tk.LEFT, padx=5)
        self.hangman_button.pack(side=tk.LEFT, padx=5)

    def open_login_dialog(self):
        user = login()
        if user:
            self.user_name = user
            self.label.config(text=f"Welcome, {self.user_name}")

    def open_register_dialog(self):
        register_user()

    def start_number_guessing(self):
        if self.user_name:
            guessing_game(self.user_name)
        else:
            messagebox.showwarning("Warning", "Please login first.")

    def start_rock_paper_scissors(self):
        if self.user_name:
            rock_paper_scissors(self.user_name)
        else:
            messagebox.showwarning("Warning", "Please login first.")

    def start_hangman(self):
        if self.user_name:
            hangman(self.user_name)
        else:
            messagebox.showwarning("Warning", "Please login first.")

if __name__ == "__main__":
    root = tk.Tk()
    app = MainWindow(root)
    root.mainloop()