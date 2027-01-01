import time
from database import save_sessions

class SessionTimer:
    def __init__(self):
        self.reset()

    def reset(self):
        self.running = False
        self.start_time = None
        self.mode = None
        self.target_seconds = None
        self.elapsed_seconds = 0

    def start(self, mode, minutes):
        self.reset()
        self.mode = mode
        if mode == 'Timed':
            self.target_seconds = minutes*60
        self.start_time = time.monotonic()
        self.running = True 
        return

    def update(self):
        if not self.running:
            return False
        end = time.monotonic()
        self.elapsed_seconds = int(end - self.start_time)
        if self.mode == 'Timed':
            return self.elapsed_seconds >= self.target_seconds
        return False

    def display_seconds(self, mode, minutes):
        if mode == 'Timed':
            target = minutes*60
            return max(0, target-self.elapsed_seconds)
        return self.elapsed_seconds

    def stop(self):
        if not self.running:
            return None
        self.update()
        self.running = False
        if self.mode == 'Timed':
            if self.elapsed_seconds >= self.target_seconds:
                duration = self.target_seconds
            else:
                return None
        else: duration = self.elapsed_seconds
        save_sessions(duration)
        return duration