from tkinter import Toplevel, Label, Entry, Button, StringVar, messagebox
import json
import os

USERS_FILE = os.path.join(os.path.dirname(__file__), "../../users.json")

class RegisterDialog:
    def __init__(self, master):
        self.master = master
        self.dialog = Toplevel(master)
        self.dialog.title("Register")
        self.dialog.geometry("300x200")

        self.username_var = StringVar()
        self.password_var = StringVar()

        Label(self.dialog, text="Username:").pack(pady=5)
        Entry(self.dialog, textvariable=self.username_var).pack(pady=5)

        Label(self.dialog, text="Password:").pack(pady=5)
        Entry(self.dialog, textvariable=self.password_var, show='*').pack(pady=5)

        Button(self.dialog, text="Register", command=self.register_user).pack(pady=20)

    def register_user(self):
        username = self.username_var.get().strip()
        password = self.password_var.get().strip()

        if not username or not password:
            messagebox.showerror("Error", "Username and password cannot be empty.")
            return

        users = self.load_users()
        if username in users:
            messagebox.showerror("Error", "Username already exists.")
            return

        users[username] = password
        self.save_users(users)
        messagebox.showinfo("Success", "User registered successfully.")
        self.dialog.destroy()

    def load_users(self):
        if os.path.exists(USERS_FILE):
            with open(USERS_FILE, "r", encoding="utf-8") as f:
                return json.load(f)
        return {}

    def save_users(self, users):
        with open(USERS_FILE, "w", encoding="utf-8") as f:
            json.dump(users, f, indent=2, ensure_ascii=False)