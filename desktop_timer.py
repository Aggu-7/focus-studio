import tkinter as tk
import math

from session_timer import SessionTimer


GOLD = "#D4AF37"
FACE = "#F4D477"
BROWN = "#704016"
BACKGROUND = "#171717"


class DesktopTimer:
    def __init__(self, root):
        self.root = root
        self.root.title("Focus Clock")
        self.root.geometry("320x430")
        self.root.resizable(False, False)
        self.root.attributes("-topmost", True)
        self.root.configure(bg=BACKGROUND)

        self.timer = SessionTimer()

        # Session mode
        self.mode = tk.StringVar(value="Timed")
        self.minutes = tk.IntVar(value=30)

        self.canvas = tk.Canvas(
            root,
            width=320,
            height=320,
            bg=BACKGROUND,
            highlightthickness=0
        )
        self.canvas.pack()

        self.canvas.bind("<Button-1>", self.on_click)

        # Mode selector
        self.mode_frame = tk.Frame(root, bg=BACKGROUND)
        self.mode_frame.pack(fill="x", padx=20)

        self.mode_buttons = []

        for mode in ("Timed", "Stopwatch"):
            button = tk.Radiobutton(
                self.mode_frame,
                text=mode,
                variable=self.mode,
                value=mode,
                command=self.on_mode_change,
                bg=GOLD,
                fg=BROWN,
                selectcolor=FACE,
                activebackground=FACE,
                font=("Segoe UI", 10, "bold")
            )
            button.pack(side="left", expand=True, fill="x")
            self.mode_buttons.append(button)

        # Duration selector
        self.duration_menu = tk.OptionMenu(
            root,
            self.minutes,
            1, 5, 10, 15, 30, 45, 60, 90, 120,
            command=self.on_duration_change
        )

        self.duration_menu.config(
            bg=GOLD,
            fg=BROWN,
            font=("Segoe UI", 11, "bold"),
            highlightthickness=0
        )
        self.duration_menu.pack(fill="x", padx=20, pady=8)

        self.status = "Click to start"
        self.refresh_id = None

        self.draw_clock()

        self.root.protocol("WM_DELETE_WINDOW", self.on_close)

    def draw_clock(self):
        c = self.canvas
        c.delete("all")
        center = 160

        # Golden clock face
        c.create_oval(
            5, 5, 315, 315,
            fill=GOLD,
            outline="black",
            width=5
        )

        c.create_oval(
            16, 16, 304, 304,
            fill=FACE,
            outline="black",
            width=2
        )

        # Minute markers
        for i in range(60):
            angle = math.radians(i * 6 - 90)
            radius = 126 if i % 5 == 0 else 133

            c.create_line(
                center + radius * math.cos(angle),
                center + radius * math.sin(angle),
                center + 142 * math.cos(angle),
                center + 142 * math.sin(angle),
                fill="black",
                width=3 if i % 5 == 0 else 1
            )

        # Clock numbers
        for number in range(1, 13):
            angle = math.radians(number * 30 - 90)

            c.create_text(
                center + 110 * math.cos(angle),
                center + 110 * math.sin(angle),
                text=str(number),
                fill=BROWN,
                font=("Georgia", 14, "bold")
            )

        # Clock hands
        elapsed = self.timer.elapsed_seconds

        for angle, length, width in [
            (elapsed / 3600 * 360 - 90, 48, 5),
            (elapsed / 60 * 360 - 90, 76, 3)
        ]:
            rad = math.radians(angle)

            c.create_line(
                center, center,
                center + length * math.cos(rad),
                center + length * math.sin(rad),
                fill=BROWN,
                width=width,
                capstyle=tk.ROUND
            )

        c.create_oval(
            155, 155, 165, 165,
            fill="black"
        )

        # Digital time
        seconds = self.timer.display_seconds(
            self.mode.get(),
            self.minutes.get()
        )

        hours, remainder = divmod(seconds, 3600)
        minutes, seconds = divmod(remainder, 60)

        if hours:
            display = f"{hours:02}:{minutes:02}:{seconds:02}"
        else:
            display = f"{minutes:02}:{seconds:02}"

        c.create_text(
            center, 195,
            text=display,
            fill=BROWN,
            font=("Consolas", 18, "bold")
        )

        c.create_text(
            center, 222,
            text=self.status,
            fill=BROWN,
            font=("Segoe UI", 9)
        )

    def on_click(self, event):
        if self.timer.running:
            self.finish_session()
        else:
            self.timer.start(
                self.mode.get(),
                self.minutes.get()
            )

            self.status = (
                "Click to cancel"
                if self.mode.get() == "Timed"
                else "Click to save"
            )

            self.set_controls_enabled(False)
            self.refresh_clock()

    def refresh_clock(self):
        self.refresh_id = None

        if not self.timer.running:
            return

        completed = self.timer.update()

        if completed:
            self.finish_session()
            return

        self.draw_clock()
        self.refresh_id = self.root.after(
            200, self.refresh_clock
        )

    def finish_session(self):
        if self.refresh_id is not None:
            self.root.after_cancel(self.refresh_id)
            self.refresh_id = None

        try:
            duration = self.timer.stop()

            if duration is None:
                self.status = "Cancelled"
            else:
                self.status = "Saved"

        except Exception as error:
            self.status = "Save failed"
            print("Database error:", error)

        self.set_controls_enabled(True)
        self.draw_clock()

    def set_controls_enabled(self, enabled):
        state = "normal" if enabled else "disabled"

        for button in self.mode_buttons:
            button.config(state=state)

        duration_state = (
            "normal"
            if enabled and self.mode.get() == "Timed"
            else "disabled"
        )

        self.duration_menu.config(state=duration_state)

    def on_mode_change(self):
        self.timer.reset()
        self.status = "Click to start"
        self.set_controls_enabled(True)
        self.draw_clock()

    def on_duration_change(self, value):
        self.timer.reset()
        self.status = "Click to start"
        self.draw_clock()

    def on_close(self):
        if self.refresh_id is not None:
            self.root.after_cancel(self.refresh_id)

        self.root.destroy()


if __name__ == "__main__":
    root = tk.Tk()
    app = DesktopTimer(root)
    root.mainloop()