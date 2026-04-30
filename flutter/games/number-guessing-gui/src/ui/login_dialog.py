from tkinter import Toplevel, Label, Entry, Button, StringVar, messagebox
import json
import os

USERS_FILE = os.path.join(os.path.dirname(__file__), '..', '..', 'users.json')

class LoginDialog:
    def __init__(self, master):
        self.master = master
        self.dialog = Toplevel(master)
        self.dialog.title("Login")
        self.dialog.geometry("300x200")

        self.username_var = StringVar()
        self.password_var = StringVar()

        Label(self.dialog, text="Username").pack(pady=10)
        Entry(self.dialog, textvariable=self.username_var).pack(pady=5)

        Label(self.dialog, text="Password").pack(pady=10)
        Entry(self.dialog, textvariable=self.password_var, show="*").pack(pady=5)

        Button(self.dialog, text="Login", command=self.login).pack(pady=20)
        Button(self.dialog, text="Cancel", command=self.dialog.destroy).pack(pady=5)

    def login(self):
        username = self.username_var.get().strip()
        password = self.password_var.get().strip()

        if self.authenticate(username, password):
            messagebox.showinfo("Login Successful", "Welcome, {}".format(username))
            self.dialog.destroy()
        else:
            messagebox.showerror("Login Failed", "Invalid username or password.")

    def authenticate(self, username, password):
        if os.path.exists(USERS_FILE):
            with open(USERS_FILE, "r", encoding="utf-8") as f:
                users = json.load(f)
                return users.get(username) == password
        return False