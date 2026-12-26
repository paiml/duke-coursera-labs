"""Load test: each user asks for the home page and then waits."""

from locust import HttpUser, between, task


class WebsiteUser(HttpUser):
    """One simulated visitor."""

    wait_time = between(5, 15)

    @task
    def index(self):
        """Ask for the home page."""
        self.client.get("/")
