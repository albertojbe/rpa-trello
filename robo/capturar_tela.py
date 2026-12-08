"""Captura uma imagem do quadro usado na atividade.

Uso (com o app rodando):
    RPA_SELENIUM_BINARY_LOCATION=/usr/bin/chromium .venv/bin/python capturar_tela.py

Em Windows/Chrome instalado, basta: .venv\\Scripts\\python capturar_tela.py
"""

import os
import time
from pathlib import Path

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

URL = os.getenv("APP_URL", "http://localhost:3000")
QUADRO = os.getenv("QUADRO", "Projeto RPA")
SAIDA = Path(__file__).parent / "saida" / "quadro-projeto-rpa.png"

options = Options()
binary = os.getenv("RPA_SELENIUM_BINARY_LOCATION")
if binary:
    options.binary_location = binary
options.add_argument("--no-sandbox")

driver = webdriver.Chrome(options=options)
try:
    driver.set_window_size(1600, 1000)
    driver.get(URL)
    wait = WebDriverWait(driver, 20)
    wait.until(
        EC.element_to_be_clickable(
            (
                By.XPATH,
                f'//div[@data-test-id="board-item"][.//h2[normalize-space()="{QUADRO}"]]',
            )
        )
    ).click()
    wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, '[data-test-id="board-detail"]')))
    wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, '[data-test-id="card"]')))
    time.sleep(1)
    SAIDA.parent.mkdir(parents=True, exist_ok=True)
    driver.save_screenshot(str(SAIDA))
    print(f"Captura salva em {SAIDA}")
finally:
    driver.quit()
