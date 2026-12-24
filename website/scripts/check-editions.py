"""Check all three implementations against a running production preview."""

import json
import os
import re
import sys
from pathlib import Path
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


base_url = (sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:4173/EUI/").rstrip("/") + "/"
base_path = urlsplit(base_url).path
website = Path(__file__).resolve().parents[1]
site = json.loads((website / ".generated/site.json").read_text(encoding="utf-8"))
artifacts = website / "artifacts"
artifacts.mkdir(exist_ok=True)
failures = []
editions = [
    ("cpp", "", "C++ / Qt Quick"),
    ("python", "pyside6/", "Python / PySide6"),
    ("qtwidgets", "qtwidgets/", "C++ / Qt Widgets"),
]


def visit(page, route=""):
    response = page.goto(base_url + route)
    assert response and response.ok, route
    if route.endswith("components/EButton.html"):
        status = "Running" if route.startswith("en/") else "已运行"
        expect(page.locator(".qml-status").first).to_contain_text(status, timeout=90000)
    else:
        page.wait_for_load_state("networkidle")
    page.evaluate("document.fonts.ready")


def nav(page, name):
    if page.viewport_size["width"] < 768:
        page.get_by_role("button", name="mobile navigation").click()
        return page.locator(".VPNavScreenMenu").get_by_role("link", name=name, exact=True)
    return page.locator(".VPNavBarMenu").get_by_role("link", name=name, exact=True)


def check_edition(page, label):
    expect(page.locator(".edition-switch a")).to_have_text([entry[2] for entry in editions])
    expect(page.locator('.edition-switch a[aria-current="page"]')).to_have_text(label)


def switch_language(page):
    page.get_by_role("button", name="切换语言", exact=True).click()
    page.get_by_role("link", name="English", exact=True).click()


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(headless=True, executable_path=os.environ.get("CHROMIUM_EXECUTABLE"))
    page = browser.new_page(viewport={"width": 1440, "height": 1000}, reduced_motion="reduce")
    page.on("pageerror", lambda error: failures.append(str(error)))
    page.on("response", lambda response: failures.append(f"{response.status}: {response.url}") if response.status >= 400 else None)
    for language in ["", "en/"]:
        guide = "Guide" if language else "指南"
        log = "Changelog" if language else "更新记录"
        components = "Components" if language else "组件"
        visit(page, language)
        expect(page.locator(".version-card h3")).to_have_text([entry[2] for entry in editions])
        for term in ["Qt Quick", "PySide6", "Qt Widgets"]:
            expect(page.locator(".intro-description")).to_contain_text(term)
            expect(page.locator(".VPFooter")).to_contain_text(term)
            expect(page.locator('meta[name="description"]')).to_have_attribute("content", re.compile(term))
        page.screenshot(path=str(artifacts / ("editions-home-en.png" if language else "editions-home-zh.png")))
        nav(page, log).click()
        page.wait_for_url(base_url + language + "changelog.html")
        check_edition(page, "C++ / Qt Quick")
        for index, (anchor, edition, label) in enumerate(editions):
            route = language + edition
            visit(page, language)
            card = page.locator(".version-card").nth(index)
            links = card.locator(".version-card-actions a")
            expect(links.first).to_have_attribute("href", base_path + language + "versions.html#" + anchor)
            expect(links.first).to_have_text("Get Gallery" if language else "下载 Gallery")
            expect(links.last).to_have_attribute("href", base_path + route + "changelog.html")
            links.nth(1).click()
            page.wait_for_url(base_url + route + "guide/getting-started.html")
            check_edition(page, label)
            sidebar = page.locator('.VPSidebar a[href*="/guide/"]')
            expect(sidebar).to_have_count(8)
            updates = page.locator('.VPSidebar a[href$="/guide/development.html"]')
            expect(updates).to_have_attribute("href", base_path + route + "guide/development.html")
            updates.click()
            page.wait_for_url(base_url + route + "guide/development.html")
            check_edition(page, label)
            expect(page.locator('.development-previews img:visible')).to_have_count(4)
            expect(page.locator(".vp-doc")).to_contain_text("EOrgChart")
            expect(page.locator(".vp-doc")).to_contain_text("ESpreadsheet")
            expect(page.locator(".vp-doc")).to_contain_text("EEquation")
            assert all(link.get_attribute("href").startswith(base_path + route + "guide/") for link in sidebar.all())
            nav(page, log).click()
            page.wait_for_url(base_url + route + "changelog.html")
            check_edition(page, label)
            nav(page, guide).click()
            page.wait_for_url(base_url + route + "guide/getting-started.html")
            nav(page, components).click()
            directory = route if anchor == "qtwidgets" else language
            page.wait_for_url(base_url + directory + "components/")
            expect(nav(page, log)).to_have_attribute("href", base_path + route + "changelog.html")
            badge = " · New" if language else " · 新增"
            catalog = "qtwidgets" if anchor == "qtwidgets" else "cpp"
            version = next(item["version"] for item in site["editions"] if item["id"] == catalog)
            new_components = [
                item["name"] for group in site["groups"] for item in group["items"]
                if not item["demo"] and item.get("introducedIn") == version
            ]
            marked = page.locator(".component-links a").filter(has=page.locator("small").filter(has_text=badge))
            expect(marked).to_have_count(len(new_components))
            assert marked.locator("span").all_text_contents() == new_components
            if anchor == "qtwidgets":
                expect(page.locator('.component-links a[href*="EUI-QtWidgets/blob/"]')).to_have_count(148)
                expect(page.locator(".component-links a")).to_have_count(204)
                page.locator("#EFormList").click()
                page.wait_for_url(base_url + directory + "components/EFormList.html")
                header = page.get_by_role("link", name="C++ header" if language else "C++ 头文件", exact=True)
                expect(header).to_have_attribute("href", re.compile(r"EUI-QtWidgets/blob/[0-9a-f]{40}/source/controls/.+\.h#L\d+$"))
                expect(page.locator("main")).to_contain_text("makeEFormList")
                expect(page.locator("main")).to_contain_text("class EFormList")
                expect(page.locator(".qml-playground")).to_have_count(0)
            nav(page, "Downloads" if language else "版本下载").click()
            page.wait_for_url(base_url + language + "versions.html#" + anchor)
            expect(page.locator(".version-options > .version-option")).to_have_count(3)
            option = page.locator(".version-option#" + anchor)
            expect(option).to_be_in_viewport()
            expect(option).to_have_class(re.compile(r"\bhash-target\b"))
            expect(option.locator('a[href*="/releases/download/"]')).to_have_count(9)
            if anchor == "qtwidgets":
                expect(option.locator('a[href*="/EUI-QtWidgets/releases/download/"]')).to_have_count(9)
                expect(option.locator('a[href*="/EUI-QtWidgets/archive/"]')).to_have_count(1)
            option.locator('a[href$="/guide/getting-started.html"]').click()
            page.wait_for_url(base_url + route + "guide/getting-started.html")
            check_edition(page, label)
        for route in ["guide/integration.html", "changelog.html"]:
            visit(page, language + route)
            cpp_content = page.locator(".vp-doc").inner_text()
            for anchor, edition, label in editions[1:] + editions[:1]:
                page.locator(".edition-switch").get_by_role("link", name=label, exact=True).click()
                page.wait_for_url(base_url + language + edition + route)
                check_edition(page, label)
                content = page.locator(".vp-doc").inner_text()
                if anchor == "cpp":
                    assert content == cpp_content
                elif anchor == "qtwidgets":
                    assert ("EUI::Widgets" if route.startswith("guide/") else "EUI-QtWidgets") in content
                elif route.startswith("guide/"):
                    assert "from eui import initialize" in content and "CMakeLists.txt" not in content
                else:
                    assert "Python / PySide6" in content and "2026-10-20" not in content
                    source = Path(__file__).resolve().parents[1] / ".generated" / language / "pyside6/changelog.md"
                    expected_items = len(re.findall(r"^\d+\. ", source.read_text(encoding="utf-8"), re.M))
                    expect(page.locator(".vp-doc li")).to_have_count(expected_items)
        visit(page, language + "qtwidgets/guide/features.html")
        expect(page.locator(".vp-doc")).to_contain_text('setProps({{"key", "id"}')
        visit(page, language + "components/EButton.html")
        page.locator(".component-meta a").click()
        page.wait_for_url(base_url + language + "qtwidgets/components/#EButton")
        expect(page.locator(".component-links a.hash-target")).to_have_id("EButton")
        expect(page.locator("#EButton")).to_be_in_viewport()
        for term in ["QWidget", "Qt Widgets"]:
            page.locator(".VPNavBarSearch button").first.click()
            page.locator(".VPLocalSearchBox input").fill(term)
            result = page.locator('.VPLocalSearchBox a[href*="/qtwidgets/guide/getting-started.html"]').first
            expect(result).to_be_visible()
            result.click()
            check_edition(page, "C++ / Qt Widgets")
            expect(page.locator("h1")).to_contain_text("Qt Widgets")
    for anchor, edition, label in editions:
        for route in [edition + "guide/integration.html", edition + "changelog.html", "versions.html#" + anchor]:
            visit(page, route)
            switch_language(page)
            page.wait_for_url(base_url + "en/" + route)
            page.reload()
            expect(nav(page, "Guide")).to_have_attribute("href", base_path + "en/" + edition + "guide/getting-started.html")
            if route.startswith("versions"):
                expect(page.locator(".version-option#" + anchor)).to_be_in_viewport()
            else:
                check_edition(page, label)
    for width in [320, 390, 768, 960, 1440]:
        page.set_viewport_size({"width": width, "height": 900})
        for dark in [False, True]:
            for route in ["", "en/", "versions.html", "en/versions.html", "changelog.html", "pyside6/changelog.html", "en/pyside6/guide/integration.html", "qtwidgets/guide/getting-started.html", "en/qtwidgets/components/"]:
                visit(page, route)
                page.evaluate("dark => document.documentElement.classList.toggle('dark', dark)", dark)
                assert page.evaluate("document.documentElement.scrollWidth <= innerWidth + 1"), (width, dark, page.url)
                assert page.locator(".version-option, .version-card, .edition-switch a").evaluate_all("links => links.every(el => el.scrollWidth <= el.clientWidth + 1)"), page.url
                if route in ["", "en/"] and width >= 768:
                    buttons = page.locator(".version-card-actions a:first-child")
                    assert buttons.evaluate_all("buttons => buttons.every(button => button.getBoundingClientRect().top === buttons[0].getBoundingClientRect().top)"), page.url
                if route.endswith("versions.html"):
                    if width < 960:
                        expect(page.locator('.version-jumps a[href="#qtwidgets"]')).to_be_in_viewport()
                    else:
                        assert page.locator(".version-option").evaluate_all("cards => cards.every(el => el.offsetTop === cards[0].offsetTop)")
                if width == 390 and route == "qtwidgets/guide/getting-started.html":
                    page.screenshot(path=str(artifacts / f"editions-mobile-{'dark' if dark else 'light'}.png"))
    page.set_viewport_size({"width": 390, "height": 844})
    visit(page, "versions.html")
    page.locator('.version-jumps a[href="#qtwidgets"]').click()
    expect(page.locator("#qtwidgets h2")).to_be_in_viewport()
    expect(page.locator(".version-option.hash-target")).to_have_id("qtwidgets")
    nav(page, "指南").click()
    page.wait_for_url(base_url + "qtwidgets/guide/getting-started.html")
    nav(page, "更新记录").click()
    page.wait_for_url(base_url + "qtwidgets/changelog.html")
    assert not failures, failures
    browser.close()

print("PASS: three editions, bilingual cards, navigation, guides, catalogs, source and release links, search, language changes, reloads, themes and 320–1440px layouts.")
