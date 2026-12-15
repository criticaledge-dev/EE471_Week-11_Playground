from django.test import SimpleTestCase


class HelloApiTests(SimpleTestCase):
    def test_hello_with_name(self):
        response = self.client.get("/api/hello/", {"name": "Ali"})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), {"message": "Hello, Ali!"})

    def test_hello_without_name(self):
        response = self.client.get("/api/hello/")
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json(), {"error": "name is required"})

    def test_hello_with_whitespace_only_name(self):
        response = self.client.get("/api/hello/", {"name": " \t\n "})
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.json(), {"error": "name is required"})
