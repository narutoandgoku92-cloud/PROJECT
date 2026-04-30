import random
import tkinter as tk
from tkinter import messagebox

class HangmanGame:
    def __init__(self, master):
        self.master = master
        self.master.title("Hangman Game")
        self.word_bank = ["apple", "banana", "carrot", "strawberry", "blueberry"]
        self.word = random.choice(self.word_bank)
        self.lives = 5
        self.guessed = set()
        self.lines = ["_"] * len(self.word)

        self.label_word = tk.Label(master, text=" ".join(self.lines), font=("Helvetica", 24))
        self.label_word.pack(pady=20)

        self.label_lives = tk.Label(master, text=f"Lives left: {self.lives}", font=("Helvetica", 16))
        self.label_lives.pack(pady=10)

        self.entry = tk.Entry(master, font=("Helvetica", 16))
        self.entry.pack(pady=10)
        self.entry.bind("<Return>", self.guess_letter)

        self.button_quit = tk.Button(master, text="Quit", command=master.quit)
        self.button_quit.pack(pady=20)

    def guess_letter(self, event):
        choice = self.entry.get().strip().lower()
        self.entry.delete(0, tk.END)

        if not choice or len(choice) != 1 or not choice.isalpha():
            messagebox.showwarning("Invalid Input", "Enter a single letter.")
            return
        if choice in self.guessed:
            messagebox.showwarning("Already Guessed", "You already guessed that letter.")
            return

        self.guessed.add(choice)

        if choice in self.word:
            for i, ch in enumerate(self.word):
                if ch == choice:
                    self.lines[i] = choice
            self.label_word.config(text=" ".join(self.lines))
            if "_" not in self.lines:
                messagebox.showinfo("Congratulations!", f"You guessed the word '{self.word}'!")
                self.master.quit()
        else:
            self.lives -= 1
            self.label_lives.config(text=f"Lives left: {self.lives}")
            if self.lives == 0:
                messagebox.showinfo("Game Over", f"Game over! The word was '{self.word}'.")
                self.master.quit()

def main():
    root = tk.Tk()
    game = HangmanGame(root)
    root.mainloop()

if __name__ == "__main__":
    main()