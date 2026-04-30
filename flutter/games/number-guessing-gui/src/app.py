import tkinter as tk
from tkinter import messagebox
from ui.login_dialog import LoginDialog
from ui.register_dialog import RegisterDialog
from ui.main_window import MainWindow
from auth import load_users, save_users

class App:
    def __init__(self, root):
        self.root = root
        self.root.title("Number Guessing Game")
        self.root.geometry("400x300")
        
        load_users()
        
        self.main_menu()

    def main_menu(self):
        self.clear_window()
        
        tk.Label(self.root, text="Welcome to the Number Guessing Game", font=("Arial", 16)).pack(pady=20)
        
        tk.Button(self.root, text="Login", command=self.open_login_dialog).pack(pady=10)
        tk.Button(self.root, text="Register", command=self.open_register_dialog).pack(pady=10)
        tk.Button(self.root, text="Exit", command=self.root.quit).pack(pady=10)

    def open_login_dialog(self):
        dialog = LoginDialog(self.root)
        if dialog.result:
            self.open_main_window(dialog.result)

    def open_register_dialog(self):
        dialog = RegisterDialog(self.root)
        if dialog.result:
            save_users()
            messagebox.showinfo("Registration", "User registered successfully!")

    def open_main_window(self, user_name):
        self.clear_window()
        main_window = MainWindow(self.root, user_name)
        main_window.pack(fill=tk.BOTH, expand=True)

    def clear_window(self):
        for widget in self.root.winfo_children():
            widget.destroy()

if __name__ == "__main__":
    root = tk.Tk()
    app = App(root)
    root.mainloop()