import unittest

from check import SITE, Page, errors, pages


class SiteTest(unittest.TestCase):
    def test_pages_are_valid(self):
        self.assertEqual(errors(), [])

    def test_links_lead_to_a_file(self):
        for path, page in pages().items():
            for link in page.links:
                if ":" in link or link.startswith("#"):
                    continue
                target = (path.parent / link.split("#")[0]).resolve()
                self.assertTrue(target.is_file(), f"{path.relative_to(SITE)} -> {link}")

    def test_an_unclosed_tag_is_reported(self):
        self.assertTrue(Page("<p>text").errors)


if __name__ == "__main__":
    unittest.main()
