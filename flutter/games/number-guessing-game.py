# ...existing code...
import random
import json
import os
import sys
import tkinter as tk
from tkinter import messagebox

USERS_FILE = os.path.join(os.path.dirname(__file__), "users.json")

# default users
users = {}
0

def load_users():
    if os.path.exists(USERS_FILE):
        try:
            with open(USERS_FILE, "r", encoding="utf-8") as f:
                data = json.load(f)
                if isinstance(data, dict):
                    users.update(data)
        except Exception:
            pass


def save_users():
    try:
        with open(USERS_FILE, "w", encoding="utf-8") as f:
            json.dump(users, f, indent=2, ensure_ascii=False)
    except Exception:
        pass


class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Games")
        self.resizable(False, False)
        load_users()
        self.current_user = None
        self._build_login_screen()

    def _clear(self):
        for w in self.winfo_children():
            w.destroy()

    def _build_login_screen(self):
        self._clear()
        frm = tk.Frame(self, padx=10, pady=10)
        frm.pack()

        tk.Label(frm, text="Username").grid(row=0, column=0, sticky="w")
        username = tk.Entry(frm)
        username.grid(row=0, column=1)

        tk.Label(frm, text="Password").grid(row=1, column=0, sticky="w")
        password = tk.Entry(frm, show="*")
        password.grid(row=1, column=1)

        def do_login():
            u = username.get().strip()
            p = password.get()
            if users.get(u) == p:
                self.current_user = u
                self._build_user_menu()
            else:
                messagebox.showerror("Login failed", "No match")

        def do_register():
            self._build_register_screen()

        tk.Button(frm, text="Login", width=10, command=do_login).grid(row=2, column=0, pady=8)
        tk.Button(frm, text="Register", width=10, command=do_register).grid(row=2, column=1, pady=8)
        tk.Button(frm, text="Exit", width=22, command=self.destroy).grid(row=3, column=0, columnspan=2, pady=4)

    def _build_register_screen(self):
        self._clear()
        frm = tk.Frame(self, padx=10, pady=10)
        frm.pack()

        tk.Label(frm, text="Choose username").grid(row=0, column=0, sticky="w")
        username = tk.Entry(frm)
        username.grid(row=0, column=1)

        tk.Label(frm, text="Choose password").grid(row=1, column=0, sticky="w")
        password = tk.Entry(frm, show="*")
        password.grid(row=1, column=1)

        def do_register():
            u = username.get().strip()
            p = password.get()
            if not u:
                messagebox.showwarning("Invalid", "Username cannot be empty.")
                return
            if u in users:
                messagebox.showwarning("Exists", "Username already exists.")
                return
            users[u] = p
            save_users()
            messagebox.showinfo("OK", "User added.")
            self._build_login_screen()

        tk.Button(frm, text="Register", width=10, command=do_register).grid(row=2, column=0, pady=8)
        tk.Button(frm, text="Back", width=10, command=self._build_login_screen).grid(row=2, column=1, pady=8)

    def _build_user_menu(self):
        self._clear()
        frm = tk.Frame(self, padx=10, pady=10)
        frm.pack()
        tk.Label(frm, text=f"Welcome, {self.current_user}").pack(pady=(0,8))

        tk.Button(frm, text="Number Guessing", width=20, command=self._open_guessing).pack(pady=4)
        tk.Button(frm, text="Rock Paper Scissors", width=20, command=self._open_rps).pack(pady=4)
        tk.Button(frm, text="Hangman", width=20, command=self._open_hangman).pack(pady=4)
        tk.Button(frm, text="Logout", width=20, command=self._logout).pack(pady=8)

    def _logout(self):
        self.current_user = None
        self._build_login_screen()

    def _open_guessing(self):
        GuessingWindow(self, self.current_user)

    def _open_rps(self):
        RPSWindow(self, self.current_user)

    def _open_hangman(self):
        HangmanWindow(self, self.current_user)


class GuessingWindow(tk.Toplevel):
    def __init__(self, parent, user):
        super().__init__(parent)
        self.title("Number Guessing")
        self.resizable(False, False)
        self.user = user
        self.lives = 5
        self.score = 0
        self.secret = random.randint(1, 10)

        tk.Label(self, text=f"Player: {user}").grid(row=0, column=0, columnspan=2, pady=6)
        self.info = tk.Label(self, text=f"Lives: {self.lives}   Score: {self.score}")
        self.info.grid(row=1, column=0, columnspan=2)

        tk.Label(self, text="Guess (1-10)").grid(row=2, column=0)
        self.entry = tk.Entry(self)
        self.entry.grid(row=2, column=1)
        self.msg = tk.Label(self, text="", fg="blue")
        self.msg.grid(row=3, column=0, columnspan=2)

        tk.Button(self, text="Submit", command=self.submit).grid(row=4, column=0, pady=6)
        tk.Button(self, text="Close", command=self.destroy).grid(row=4, column=1, pady=6)

    def submit(self):
        s = self.entry.get().strip()
        if not s:
            return
        if s.lower() == "quit":
            self.destroy()
            return
        try:
            guess = int(s)
        except ValueError:
            self.msg.config(text="Please enter a number.")
            return
        if guess == self.secret:
            self.score += 2
            self.msg.config(text="Correct! New number chosen.")
            self.secret = random.randint(1, 10)
        else:
            self.lives -= 1
            if self.score > 0:
                self.score -= 1
            self.msg.config(text=f"Wrong. The secret was hidden. Lives left: {self.lives}")
        self.info.config(text=f"Lives: {self.lives}   Score: {self.score}")
        self.entry.delete(0, tk.END)
        if self.lives <= 0:
            messagebox.showinfo("Game over", f"{self.user}: Your score is {self.score}")
            self.destroy()


class RPSWindow(tk.Toplevel):
    def __init__(self, parent, user):
        super().__init__(parent)
        self.title("Rock Paper Scissors")
        self.resizable(False, False)
        self.user = user
        self.lives = 5
        self.score = 0
        tk.Label(self, text=f"Player: {user}").pack(pady=(6,0))
        self.info = tk.Label(self, text=f"Lives: {self.lives}   Score: {self.score}")
        self.info.pack()

        btns = tk.Frame(self)
        btns.pack(pady=6)
        for choice in ("rock", "paper", "scissors"):
            tk.Button(btns, text=choice.title(), width=10, command=lambda c=choice: self.play(c)).pack(side="left", padx=4)

        self.msg = tk.Label(self, text="", fg="blue")
        self.msg.pack(pady=4)
        tk.Button(self, text="Close", command=self.destroy).pack(pady=4)

    def play(self, user_choice):
        comp = random.choice(["rock", "paper", "scissors"])
        if user_choice == comp:
            result = "Draw."
        elif (user_choice == "paper" and comp == "rock") or (user_choice == "rock" and comp == "scissors") or (user_choice == "scissors" and comp == "paper"):
            result = "You win this round."
            self.score += 2
        else:
            result = "You lost this round."
            if self.score > 0:
                self.score -= 1
            self.lives -= 1
        self.info.config(text=f"Lives: {self.lives}   Score: {self.score}")
        self.msg.config(text=f"Computer chose {comp}. {result}")
        if self.lives <= 0:
            messagebox.showinfo("Game over", f"{self.user}: Your score is {self.score}")
            self.destroy()


class HangmanWindow(tk.Toplevel):
    def __init__(self, parent, user):
        super().__init__(parent)
        self.title("Hangman")
        self.resizable(False, False)
        self.user = user
        self.word_bank = ["apple", "banana", "carrot", "strawberry", "blueberry"]
        self.word = random.choice(self.word_bank)
        self.lives = 5
        self.guessed = set()
        self.lines = ["_"] * len(self.word)

        tk.Label(self, text=f"Player: {user}").grid(row=0, column=0, columnspan=3, pady=6)
        self.word_lbl = tk.Label(self, text=" ".join(self.lines), font=("Consolas", 14))
        self.word_lbl.grid(row=1, column=0, columnspan=3, pady=4)
        self.lives_lbl = tk.Label(self, text=f"Lives: {self.lives}")
        self.lives_lbl.grid(row=2, column=0, columnspan=3)

        tk.Label(self, text="Letter").grid(row=3, column=0)
        self.entry = tk.Entry(self, width=5)
        self.entry.grid(row=3, column=1)
        tk.Button(self, text="Guess", command=self.guess).grid(row=3, column=2, padx=4)
        self.msg = tk.Label(self, text="", fg="blue")
        self.msg.grid(row=4, column=0, columnspan=3, pady=4)
        tk.Button(self, text="Close", command=self.destroy).grid(row=5, column=0, columnspan=3, pady=6)

    def guess(self):
        ch = self.entry.get().strip().lower()
        self.entry.delete(0, tk.END)
        if not ch or len(ch) != 1 or not ch.isalpha():
            self.msg.config(text="Enter a single letter.")
            return
        if ch in self.guessed:
            self.msg.config(text="Already guessed.")
            return
        self.guessed.add(ch)
        if ch in self.word:
            for i, c in enumerate(self.word):
                if c == ch:
                    self.lines[i] = ch
            self.msg.config(text="Correct!")
        else:
            self.lives -= 1
            self.msg.config(text="Wrong guess!")
        self.word_lbl.config(text=" ".join(self.lines))
        self.lives_lbl.config(text=f"Lives: {self.lives}")
        if "_" not in self.lines:
            messagebox.showinfo("Won", f"Well done {self.user}! The word was '{self.word}'.")
            self.destroy()
        elif self.lives <= 0:
            messagebox.showinfo("Lost", f"Game over. The word was '{self.word}'.")
            self.destroy()


if __name__ == "__main__":
    app = App()
    app.mainloop()
# ...existing code...