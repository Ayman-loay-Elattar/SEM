from playwright.sync_api import sync_playwright
import time

with sync_playwright() as p:
    browser = p.chromium.launch(
        executable_path=__import__("os").getenv("CHROMIUM_PATH")
    )
    page = browser.new_page(viewport={"width": 1440, "height": 980})
    page.set_default_timeout(5500)
    page.on("pageerror", lambda x: print("JS ERROR", x))
    page.on("response", lambda x: print(x.status, x.url) if x.status >= 400 else None)
    page.route("https://**", lambda r: r.abort())
    page.goto("http://127.0.0.1:8000")
    page.click("#authSubmit")
    page.wait_for_timeout(1500)
    print(page.locator("#authError").text_content())
    page.screenshot(path="home.png")
    for name in [
        "devices",
        "automation",
        "alerts",
        "billing",
        "analytics",
        "reports",
        "operations",
    ]:
        page.click(".nav-item[data-page=" + name + "]")
        if name == "reports":
            page.click("#runReport")
            page.wait_for_selector("#reportGrid tr")
        print(name, page.locator("#" + name + "Page").inner_text()[:60])
    page.click(".nav-item[data-page=reports]")
    page.select_option("#reportType","dashboards")
    page.wait_for_selector("#savedPanels meter")
    page.click(".nav-item[data-page=operations]")
    page.click("[data-task=goal]")
    page.fill("[name=name]", "UI Goal")
    page.fill("[name=target]", "600")
    page.fill("[name=start]", "2026-01-01")
    page.fill("[name=end]", "2026-01-31")
    page.click("#dialogConfirm")
    page.wait_for_timeout(900)
    print(
        "dialog",
        page.locator("#actionDialog").is_visible(),
        page.locator("#dialogError").inner_text(),
    )
    page.click(".nav-item[data-page=reports]")
    page.select_option("#reportType", "goals")
    page.wait_for_selector('td:text("UI Goal")')
    page.reload()
    page.wait_for_selector(".device-card", state="attached")
    print("browser PASS")
    browser.close()
