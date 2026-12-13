"""Le site servi comme en local, interrogé en HTTP."""

import socket
import subprocess
import sys
import time
import unittest
import urllib.request

from check import SITE


class SiteFuncTest(unittest.TestCase):
    def setUp(self):
        with socket.socket() as listener:
            listener.bind(("127.0.0.1", 0))
            port = listener.getsockname()[1]
        self.address = f"http://127.0.0.1:{port}"
        command = [sys.executable, "-m", "http.server", str(port), "--bind", "127.0.0.1", "--directory", str(SITE)]
        server = subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.addCleanup(server.wait, 30)
        self.addCleanup(server.terminate)

    def get(self, path):
        """Réponse du serveur, qui a le temps de démarrer."""
        for _ in range(100):
            try:
                with urllib.request.urlopen(self.address + path, timeout=10) as response:
                    return response.read().decode()
            except urllib.error.HTTPError:
                raise
            except OSError:
                time.sleep(0.1)
        self.fail(f"{self.address} ne répond pas")

    def test_server_answers(self):
        self.assertEqual(self.get("/health").strip(), "ok")
        self.assertIn("demo-web-statique-3", self.get("/"))


if __name__ == "__main__":
    unittest.main()
