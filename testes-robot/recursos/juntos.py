"""Faz o mesmo pedido várias vezes no mesmo instante, como caixas diferentes vendendo juntos."""

from concurrent.futures import ThreadPoolExecutor
from threading import Barrier

import requests


def pedir_ao_mesmo_tempo(endereco: str, corpo: dict, vezes: int) -> list[int]:
    """Devolve a situação de cada resposta: 201 quando passou, 400 quando o sistema recusou."""
    largada = Barrier(vezes)

    def pedir(_):
        largada.wait()
        return requests.post(endereco, json=dict(corpo), timeout=60).status_code

    with ThreadPoolExecutor(vezes) as caixas:
        return list(caixas.map(pedir, range(vezes)))
