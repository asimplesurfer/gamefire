#!/usr/bin/env python3
"""Sintetiza los efectos de sonido del juego y los deja en godot/audio/<nombre>.wav.

    python3 tools/sonido/sonidos.py              todos
    python3 tools/sonido/sonidos.py apoya cae    solo esos
    python3 tools/sonido/sonidos.py --lista      los nombres
    python3 tools/sonido/sonidos.py --a <dir>    en otra carpeta

No usa grabaciones. Cada sonido se arma con tres cosas: modos amortiguados (el golpe de
una pieza de madera, una chapa), ruido filtrado (soplos, agua, escombros) y notas de
marimba para lo que es de la interfaz. Sale siempre lo mismo: el azar de cada sonido
parte de su nombre. Necesita numpy.
"""
import os
import sys
import wave
import zlib

import numpy as np

SR = 44100
RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
SALIDA = os.path.join(RAIZ, 'godot', 'audio')


# ---------- piezas ----------

def t(dur):
    return np.arange(int(round(SR * dur))) / SR


def cola(y, ms=18.0):
    """Apaga el final de una capa, para que no corte en seco al terminar su duración."""
    n = min(len(y), int(ms / 1000 * SR))
    y[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    return y


def modos(dur, parciales):
    """Suma de senos amortiguados: [(frecuencia, amplitud, tau en segundos)]."""
    tt = t(dur)
    y = np.zeros_like(tt)
    for f, a, tau in parciales:
        if f < SR * 0.45:
            y += a * np.sin(2 * np.pi * f * tt) * np.exp(-tt / tau)
    return cola(y)


def barrido(dur, f0, f1, tau, vuelta=0.25):
    """Un seno que baja (o sube) de f0 a f1 y se apaga: el cuerpo grave de un golpe."""
    tt = t(dur)
    f = f1 + (f0 - f1) * np.exp(-tt / (dur * vuelta))
    return cola(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-tt / tau))


def banda(f, lo, hi, orden=3):
    g = np.ones_like(f)
    if lo:
        g *= 1 / np.sqrt(1 + (lo / np.maximum(f, 1e-6)) ** (2 * orden))
    if hi:
        g *= 1 / np.sqrt(1 + (f / hi) ** (2 * orden))
    return g


def filtrar(y, lo=0, hi=0, pend=0.0, orden=3):
    """Pasabanda en el dominio de la frecuencia; pend es la inclinación en dB por octava."""
    n = len(y)
    f = np.fft.rfftfreq(n, 1 / SR)
    g = banda(f, lo, hi, orden)
    if pend:
        g = g * (np.maximum(f, 20) / 1000.0) ** (pend / 6.02)
    return np.fft.irfft(np.fft.rfft(y) * g, n)


def ruido(rng, dur, lo, hi, pend=0.0):
    y = filtrar(rng.standard_normal(int(round(SR * dur))), lo, hi, pend)
    return y / (np.max(np.abs(y)) + 1e-9)


def loma(dur, pico=0.5, forma=1.0):
    """Envolvente que sube y baja; pico dice en qué parte del tiempo está lo más alto."""
    x = t(dur) / dur
    e = np.where(x < pico, x / pico, (1 - x) / (1 - pico))
    return np.sin(np.clip(e, 0, 1) * np.pi / 2) ** (2 * forma)


def caida(dur, tau):
    return cola(np.exp(-t(dur) / tau), 4.0)


def soplo(rng, dur, desde, hasta, pico=0.55, forma=1.0):
    """Un soplo de aire cuya banda se corre de `desde` a `hasta` (lo, hi)."""
    a = ruido(rng, dur, desde[0], desde[1])
    b = ruido(rng, dur, hasta[0], hasta[1])
    w = t(dur) / dur
    w = w * w * (3 - 2 * w)
    return ((1 - w) * a + w * b) * loma(dur, pico, forma)


def poner(base, capa, inicio=0.0, ganancia=1.0):
    """Suma `capa` sobre `base` a partir de `inicio` segundos, alargando si hace falta."""
    i = int(round(inicio * SR))
    n = max(len(base), i + len(capa))
    y = np.zeros(n)
    y[:len(base)] = base
    y[i:i + len(capa)] += capa * ganancia
    return y


def madera(rng, f, tau=0.05, brillo=1.0):
    """El golpe de un taco de madera: modos no armónicos, un cuerpo grave y el chasquido."""
    dur = min(0.7, tau * 7 + 0.02)
    y = modos(dur, [(f, 1.0, tau), (f * 2.42, 0.5 * brillo, tau * 0.6), (f * 4.1, 0.28 * brillo, tau * 0.38), (f * 6.3, 0.14 * brillo, tau * 0.25)])
    y += 0.5 * modos(dur, [(f * 0.38, 1.0, tau * 0.7)])
    return poner(y, ruido(rng, 0.006, 1200, 8000) * caida(0.006, 0.0015), 0, 0.35 * brillo)


def marimba(rng, f, tau=0.1):
    dur = min(1.6, tau * 6 + 0.02)
    y = modos(dur, [(f, 1.0, tau), (f * 4.0, 0.22, tau * 0.3), (f * 9.6, 0.05, tau * 0.12)])
    return poner(y, ruido(rng, 0.008, 800, 5000) * caida(0.008, 0.002), 0, 0.12)


def campana(f, tau=0.22):
    dur = min(1.6, tau * 6)
    y = modos(dur, [(f, 1.0, tau), (f * 2.0, 0.25, tau * 0.55), (f * 3.01, 0.08, tau * 0.3)])
    n = int(0.005 * SR)
    y[:n] *= np.linspace(0, 1, n) ** 2
    return y


def chapa(rng, parciales, golpe=0.3):
    """Un golpe en metal: modos largos y desparejos, con el chasquido del contacto."""
    dur = min(1.2, max(p[2] for p in parciales) * 6)
    y = modos(dur, parciales)
    return poner(y, ruido(rng, 0.005, 2000, 9000) * caida(0.005, 0.0012), 0, golpe)


def tic(rng, f=2600, fuerza=1.0):
    y = modos(0.07, [(f, 0.5, 0.008), (f * 0.44, 1.0, 0.015)])
    return poner(y, ruido(rng, 0.004, 2500, 9000) * caida(0.004, 0.001), 0, 0.4) * fuerza


def tambor(dur, f0, f1, tau):
    return barrido(dur, f0, f1, tau)


# ---------- los sonidos ----------

def toma(rng):
    y = madera(rng, 760, 0.022, 0.7)
    return poner(y, soplo(rng, 0.06, (900, 3000), (2000, 7000), 0.4), 0, 0.12)


def apoya(rng):
    y = madera(rng, 410, 0.06, 1.0)
    y = poner(y, tambor(0.14, 150, 85, 0.04), 0, 0.8)
    return poner(y, madera(rng, 455, 0.035, 0.7), 0.105, 0.2)          # el rebote corto


def desliza(rng):
    return soplo(rng, 0.2, (500, 2200), (380, 1500), 0.45)


def cursor(rng):
    return madera(rng, 1250, 0.010, 0.5)


def menu(rng):
    y = madera(rng, 540, 0.03, 0.5) * 0.8
    return poner(y, ruido(rng, 0.07, 900, 4000) * loma(0.07, 0.25), 0, 0.22)


def confirmar(rng):
    y = marimba(rng, 659.26, 0.09)
    return poner(y, marimba(rng, 987.77, 0.11), 0.075, 0.9)


def cancelar(rng):
    y = marimba(rng, 440.0, 0.08)
    return poner(y, marimba(rng, 329.63, 0.09), 0.07, 0.8)


def pagina(rng):
    y = ruido(rng, 0.05, 1500, 6000) * loma(0.05, 0.3) * 0.5
    return poner(y, madera(rng, 900, 0.012, 0.4), 0.004, 0.6)


def tajo(rng):
    return soplo(rng, 0.2, (500, 1800), (1500, 5000), 0.6, 1.3)


def arco(rng):
    f = 196.0
    dur = 0.4
    tt = t(dur)
    afin = 1 + 0.06 * np.exp(-tt / 0.012)                              # la cuerda suelta arranca tirante
    fase = 2 * np.pi * np.cumsum(f * afin) / SR
    y = np.zeros_like(tt)
    for k in range(1, 11):
        y += (1.0 / k) * np.sin(k * fase) * np.exp(-tt / (0.09 / k ** 0.7))
    y = cola(y)
    y = poner(y, ruido(rng, 0.006, 1500, 7000) * caida(0.006, 0.0015), 0, 0.5)
    return poner(y, soplo(rng, 0.17, (2000, 6000), (1200, 4000), 0.3), 0.03, 0.55)


def golpe(rng):
    y = tambor(0.22, 130, 62, 0.05)
    y = poner(y, ruido(rng, 0.12, 250, 2600) * caida(0.12, 0.03), 0, 0.8)
    return poner(y, madera(rng, 300, 0.04, 0.8), 0, 0.5)


def golpe_fuerte(rng):
    y = tambor(0.34, 120, 48, 0.08)
    y = poner(y, ruido(rng, 0.2, 200, 3500) * caida(0.2, 0.05), 0, 0.9)
    y = poner(y, madera(rng, 240, 0.06, 1.0), 0, 0.5)
    y = poner(y, ruido(rng, 0.08, 400, 4000) * caida(0.08, 0.02), 0.032, 0.5)
    return poner(y, modos(0.6, [(1730, 0.12, 0.14), (2590, 0.08, 0.11), (4100, 0.05, 0.08)]), 0.004, 1.0)


def bloqueo(rng):
    y = chapa(rng, [(540, 1.0, 0.12), (1370, 0.7, 0.16), (2230, 0.5, 0.12), (3210, 0.35, 0.09), (4380, 0.2, 0.06)])
    return poner(y, tambor(0.12, 140, 90, 0.03), 0, 0.6)


def fallo(rng):
    return soplo(rng, 0.26, (1200, 4500), (400, 1500), 0.35)


def cae(rng):
    """Una pieza de madera que se voltea: un golpe y un traqueteo que se acelera."""
    y = np.zeros(1)
    golpes = [(0.0, 360, 0.05, 1.0), (0.13, 430, 0.04, 0.6), (0.22, 390, 0.035, 0.42), (0.285, 470, 0.03, 0.28), (0.33, 420, 0.028, 0.18), (0.362, 450, 0.025, 0.11)]
    for cuando, f, tau, g in golpes:
        y = poner(y, madera(rng, f, tau, 0.9), cuando, g)
    y = poner(y, tambor(0.16, 140, 80, 0.05), 0, 0.6)
    return poner(y, ruido(rng, 0.38, 80, 420) * loma(0.38, 0.2), 0.02, 0.22)


def cura(rng):
    y = np.zeros(1)
    for i, f in enumerate([1046.5, 1318.5, 1568.0]):
        y = poner(y, campana(f, 0.22), i * 0.08, 1.0 - 0.12 * i)
    return poner(y, ruido(rng, 0.5, 5000, 9000) * loma(0.5, 0.2), 0, 0.03)


def escapa(rng):
    y = marimba(rng, 587.33, 0.09)
    y = poner(y, marimba(rng, 880.0, 0.12), 0.09, 0.95)
    return poner(y, soplo(rng, 0.3, (800, 2500), (2500, 7000), 0.6), 0.0, 0.22)


def puerta(rng):
    y = tic(rng, 2400, 0.7)                                             # el pestillo
    y = poner(y, ruido(rng, 0.34, 70, 500, -3) * loma(0.34, 0.4), 0.05, 0.7)    # la hoja que corre
    tt = t(0.3)
    chirrido = np.sin(2 * np.pi * np.cumsum(520 - 90 * tt / 0.3 + 6 * np.sin(2 * np.pi * 23 * tt)) / SR) * loma(0.3, 0.5)
    y = poner(y, chirrido, 0.06, 0.05)
    y = poner(y, tambor(0.28, 95, 55, 0.07), 0.38, 1.0)                 # el tope
    y = poner(y, chapa(rng, [(310, 1.0, 0.16), (742, 0.6, 0.12), (1185, 0.35, 0.09), (1910, 0.2, 0.06)], 0.2), 0.38, 0.5)
    return poner(y, ruido(rng, 0.1, 300, 3000) * caida(0.1, 0.025), 0.38, 0.4)


def palanca(rng):
    y = np.zeros(1)
    for i, cuando in enumerate([0.0, 0.075, 0.14, 0.195]):                # el trinquete
        y = poner(y, tic(rng, 2600 + 90 * i), cuando, 0.5 + 0.1 * i)
    y = poner(y, tambor(0.32, 100, 50, 0.08), 0.27, 1.0)
    y = poner(y, chapa(rng, [(260, 1.0, 0.2), (640, 0.5, 0.15), (1420, 0.25, 0.1)], 0.25), 0.27, 0.5)
    return poner(y, ruido(rng, 0.55, 3000, 9000) * caida(0.55, 0.16), 0.3, 0.1)   # el agua que empieza


def _borboteo(rng, dur, lo=5.0, hi=14.0, hondo=0.25):
    m = ruido(rng, dur, lo, hi)
    return 1 + hondo * m


def agua(rng):
    dur = 2.3
    tt = t(dur)
    env = (1 - np.exp(-tt / 0.07)) * np.where(tt < 1.1, 1.0, np.exp(-(tt - 1.1) / 0.42))
    y = ruido(rng, dur, 150, 6000, -3) * env * _borboteo(rng, dur)
    y = poner(y, ruido(rng, dur, 35, 160) * env, 0, 0.8)
    return poner(y, ruido(rng, 0.3, 800, 8000) * caida(0.3, 0.08), 0.04, 0.55)


def arrastre(rng):
    dur = 0.65
    tt = t(dur)
    y = ruido(rng, dur, 300, 7000, -2) * (1 - np.exp(-tt / 0.012)) * np.exp(-tt / 0.16)
    y = poner(y, tambor(0.32, 90, 50, 0.09), 0, 0.6)
    for cuando, f in [(0.12, 620), (0.2, 980), (0.27, 760), (0.36, 1240)]:   # burbujas
        b = t(0.045)
        y = poner(y, np.sin(2 * np.pi * np.cumsum(f * (1 + 6 * b)) / SR) * loma(0.045, 0.3), cuando, 0.1)
    return y


def derrumbe(rng):
    dur = 2.4
    tt = t(dur)
    y = np.zeros(len(tt))
    for cuando, f in [(0.0, 230), (0.13, 180), (0.31, 260)]:               # las grietas que saltan
        y = poner(y, ruido(rng, 0.05, 1500, 9000) * caida(0.05, 0.008), cuando, 0.55)
        y = poner(y, madera(rng, f, 0.03, 1.0), cuando, 0.45)
    g = t(1.0)                                                             # la chapa que cede
    f = 210 - 70 * g + 5 * np.sin(2 * np.pi * 17 * g)
    fase = 2 * np.pi * np.cumsum(f) / SR
    y = poner(y, (np.sin(fase) + 0.5 * np.sin(2 * fase) + 0.3 * np.sin(3.02 * fase)) * loma(1.0, 0.45), 0.1, 0.1)
    env = (1 - np.exp(-np.maximum(tt - 0.25, 0) / 0.3)) * np.where(tt < 1.15, 1.0, np.exp(-(tt - 1.15) / 0.4))
    y = poner(y, ruido(rng, dur, 28, 180) * env, 0, 1.0)                   # el temblor
    y = poner(y, ruido(rng, dur, 200, 2500, -4) * env * _borboteo(rng, dur, 8, 30, 0.6), 0, 0.33)
    for _ in range(18):                                                    # los escombros
        cuando = rng.uniform(0.45, 1.75)
        fuerza = rng.uniform(0.12, 0.42) * (1.0 if cuando < 1.3 else 0.6)
        y = poner(y, madera(rng, rng.uniform(160, 700), rng.uniform(0.02, 0.05), 0.8), cuando, fuerza)
    for cuando in (0.72, 1.28):
        y = poner(y, chapa(rng, [(rng.uniform(380, 520), 1.0, 0.12), (rng.uniform(900, 1300), 0.5, 0.1), (2260, 0.25, 0.07)], 0.3), cuando, 0.16)
    return y


def turno(rng):
    y = madera(rng, 820, 0.05, 0.8)
    y = poner(y, madera(rng, 1090, 0.06, 0.8), 0.13, 0.95)
    return poner(y, tambor(0.34, 140, 90, 0.1), 0, 0.6)


def turno_vecinos(rng):
    y = marimba(rng, 392.0, 0.1)
    return poner(y, marimba(rng, 523.25, 0.12), 0.12, 0.9)


def turno_guardia(rng):
    y = tambor(0.6, 95, 55, 0.16)
    y = poner(y, tambor(0.6, 95, 52, 0.18), 0.17, 0.85)
    y = poner(y, ruido(rng, 0.15, 1500, 5000) * caida(0.15, 0.03), 0, 0.1)
    y = poner(y, ruido(rng, 0.15, 1500, 5000) * caida(0.15, 0.03), 0.17, 0.08)
    return poner(y, marimba(rng, 146.83, 0.2), 0.17, 0.4)


def victoria(rng):
    y = np.zeros(1)
    for i, f in enumerate([523.25, 659.26, 783.99, 1046.5]):
        y = poner(y, marimba(rng, f, 0.18), i * 0.12, 0.85)
    for f, g in [(523.25, 0.7), (659.26, 0.6), (783.99, 0.6), (1046.5, 0.7)]:
        y = poner(y, marimba(rng, f, 0.5), 0.62, g)
    y = poner(y, campana(1568.0, 0.5), 0.62, 0.12)
    y = poner(y, campana(2093.0, 0.45), 0.66, 0.08)
    return poner(y, tambor(0.4, 130, 80, 0.12), 0.62, 0.5)


def derrota(rng):
    y = np.zeros(1)
    for i, f in enumerate([440.0, 349.23, 293.66]):
        y = poner(y, marimba(rng, f, 0.25), i * 0.2, 0.85)
    y = poner(y, marimba(rng, 146.83, 0.6), 0.66, 1.0)
    y = poner(y, marimba(rng, 220.0, 0.5), 0.66, 0.35)
    return poner(y, tambor(0.7, 90, 48, 0.22), 0.66, 0.7)


# nombre: (función, pico en dB). El pico reparte el volumen entre los sonidos: los de la
# interfaz van bajos, los del tablero más arriba.
# ---------- la nave ----------

def racha(rng):
    """El aire de la sala que se va de golpe por las aberturas."""
    dur = 2.3
    tt = t(dur)
    env = loma(dur, 0.32, 1.2)
    y = soplo(rng, dur, (120, 900), (500, 5000), 0.32, 1.2)
    y = poner(y, ruido(rng, dur, 40, 180) * env, 0, 0.8)
    silbo = np.sin(2 * np.pi * np.cumsum(700 + 900 * loma(dur, 0.35) + 40 * np.sin(2 * np.pi * 5 * tt)) / SR) * env ** 2
    y = poner(y, silbo, 0, 0.06)
    for cuando, f in [(0.35, 210), (0.8, 160), (1.2, 250)]:               # chapas que tiemblan
        y = poner(y, chapa(rng, [(f, 1.0, 0.12), (f * 2.3, 0.5, 0.09), (f * 3.9, 0.3, 0.06)], 0.2), cuando, 0.18)
    return y


def soldar(rng):
    dur = 0.95
    tt = t(dur)
    env = (1 - np.exp(-tt / 0.02)) * np.where(tt < 0.7, 1.0, np.exp(-(tt - 0.7) / 0.08))
    corte = 0.55 + 0.45 * (ruido(rng, dur, 18, 60) > 0.1)                  # el arco que se corta y vuelve
    y = ruido(rng, dur, 2500, 11000, 2) * corte * env
    zumbido = np.sign(np.sin(2 * np.pi * 118 * tt)) * 0.5 + np.sin(2 * np.pi * 236 * tt) * 0.4
    y = poner(y, filtrar(zumbido, 80, 1800) * env, 0, 0.25)
    for _ in range(7):                                                    # chispas
        y = poner(y, tic(rng, 3200 + rng.uniform(-600, 1600), 0.6), rng.uniform(0.03, 0.75), 0.35)
    return y


def sellada(rng):
    """La plancha queda firme y el aire deja de salir."""
    y = tambor(0.3, 120, 55, 0.08)
    y = poner(y, chapa(rng, [(240, 1.0, 0.22), (585, 0.6, 0.16), (1130, 0.35, 0.1), (1760, 0.2, 0.07)], 0.3), 0, 0.6)
    y = poner(y, ruido(rng, 0.5, 3000, 10000) * caida(0.5, 0.1), 0.02, 0.2)
    y = poner(y, campana(784.0, 0.18), 0.22, 0.25)
    return poner(y, campana(1174.7, 0.22), 0.32, 0.22)


def enjambre(rng):
    y = np.zeros(1)
    cuando = 0.0
    for _ in range(14):                                                   # patas sobre la chapa
        cuando += rng.uniform(0.018, 0.06)
        y = poner(y, tic(rng, rng.uniform(1500, 4200), 0.7), cuando, rng.uniform(0.3, 0.7))
    tt = t(0.5)
    chillido = np.sin(2 * np.pi * np.cumsum(900 + 700 * tt / 0.5 + 120 * np.sin(2 * np.pi * 38 * tt)) / SR) * loma(0.5, 0.3)
    y = poner(y, filtrar(chillido, 600, 5000), 0.05, 0.12)
    return poner(y, ruido(rng, 0.45, 150, 900) * loma(0.45, 0.3), 0, 0.3)


def anclaje(rng):
    """Los anclajes del piso se encienden."""
    y = np.zeros(1)
    for i, f in enumerate([392.0, 587.33, 783.99]):
        y = poner(y, campana(f, 0.3), i * 0.07, 0.8 - 0.15 * i)
    y = poner(y, np.sin(2 * np.pi * 98 * t(0.6)) * loma(0.6, 0.25), 0, 0.35)
    return poner(y, ruido(rng, 0.5, 4000, 9000) * loma(0.5, 0.2), 0, 0.03)


def alarma(rng):
    y = np.zeros(1)
    for i in range(3):
        tt = t(0.2)
        tono = np.sin(2 * np.pi * 660 * tt) + 0.4 * np.sin(2 * np.pi * 1320 * tt)
        y = poner(y, cola(tono * loma(0.2, 0.15, 0.6)), i * 0.3, 0.6)
    return y


def sirena(rng):
    """La alarma de la sala cuando va a soplar la racha: dos tonos graves de bocina, dos veces."""
    dur = 0.52
    tt = t(dur)
    y = np.zeros(1)
    for i, f in enumerate((466.2, 349.2, 466.2, 349.2)):
        fase = 2 * np.pi * f * tt + 0.05 * np.sin(2 * np.pi * 26 * tt)
        tono = np.tanh(1.8 * (np.sin(fase) + 0.5 * np.sin(2 * fase) + 0.3 * np.sin(3 * fase)))
        forma = np.minimum(1, tt / 0.025) * np.minimum(1, (dur - tt) / 0.09)
        y = poner(y, filtrar(tono, 160, 2600) * forma, i * 0.5, 0.7)
    n = len(y)
    for eco, g in ((0.09, 0.3), (0.19, 0.2), (0.31, 0.12)):          # la chapa de la sala la devuelve
        y = poner(y, filtrar(y[:n], 200, 1500), eco, g)
    return y


def laser(rng):
    tt = t(0.22)
    y = cola(np.sin(2 * np.pi * np.cumsum(2400 * np.exp(-tt / 0.06) + 500) / SR) * np.exp(-tt / 0.07))
    return poner(y, ruido(rng, 0.12, 3000, 9000) * caida(0.12, 0.03), 0, 0.25)


def deshielo(rng):
    """Una cápsula de sueño que se abre: el sello que cede, el vapor frío y el tono de listo."""
    y = tambor(0.25, 150, 70, 0.07) * 0.6
    y = poner(y, soplo(rng, 1.3, (900, 5200), (2600, 11000), 0.16, 0.8), 0.04, 0.9)
    y = poner(y, ruido(rng, 1.1, 200, 900) * loma(1.1, 0.2, 1.4), 0.05, 0.25)
    for i, f in enumerate([523.25, 659.25, 987.77]):
        y = poner(y, campana(f, 0.34), 0.55 + i * 0.11, 0.42 - 0.07 * i)
    return y


def apagon(rng):
    """Se corta la luz de la sala: el golpe seco del disyuntor, los balastos que se apagan
    (un zumbido que cae) y un chisporroteo corto en los cables."""
    y = tambor(0.16, 210, 60, 0.035)
    y = poner(y, ruido(rng, 0.03, 1800, 7000) * caida(0.03, 0.008), 0.0, 0.5)
    tt = t(1.1)
    f = 118 * np.exp(-tt / 0.55) + 28
    zumbido = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.45 * np.sin(2 * np.pi * np.cumsum(2 * f) / SR) + 0.2 * np.sin(2 * np.pi * np.cumsum(3 * f) / SR)
    y = poner(y, cola(zumbido * np.exp(-tt / 0.42)), 0.03, 0.7)
    for i, cuando in enumerate([0.22, 0.31, 0.47]):
        y = poner(y, ruido(rng, 0.025, 3000, 9500) * caida(0.025, 0.006), cuando, 0.3 - 0.07 * i)
    return y


def revienta(rng):
    """La tapa del registro que salta: un golpe sordo de chapa gruesa y los pedazos que caen."""
    y = tambor(0.5, 95, 38, 0.13)
    y = poner(y, chapa(rng, [(140, 1.0, 0.3), (377, 0.7, 0.22), (820, 0.45, 0.14), (1490, 0.25, 0.09)], 0.5), 0, 0.8)
    y = poner(y, ruido(rng, 0.5, 300, 5000, 1) * caida(0.5, 0.1), 0, 0.5)
    for _ in range(6):
        y = poner(y, chapa(rng, [(rng.uniform(500, 1400), 1.0, 0.07), (rng.uniform(1800, 3200), 0.5, 0.05)], 0.25), rng.uniform(0.25, 0.85), rng.uniform(0.12, 0.3))
    return y


def experiencia(rng):
    """La barra de experiencia que se llena: una escalerita corta, de madera."""
    y = np.zeros(1)
    for i, f in enumerate([659.26, 739.99, 830.61, 987.77]):
        y = poner(y, marimba(rng, f, 0.06), i * 0.07, 0.6)
    return y


def nivel(rng):
    """Subir de nivel: tres notas que suben y un acorde abierto con su campana."""
    y = np.zeros(1)
    for i, f in enumerate([587.33, 739.99, 880.0]):
        y = poner(y, marimba(rng, f, 0.14), i * 0.09, 0.85)
    for f, g in [(587.33, 0.5), (880.0, 0.6), (1174.66, 0.7)]:
        y = poner(y, marimba(rng, f, 0.45), 0.3, g)
    return poner(y, campana(1760.0, 0.4), 0.3, 0.1)


# Un logro que se consigue: más largo y con más voces cuanto más difícil (ver src/data/logros.js).

def _viento(f, dur, brillo=1.0):
    """Una nota sostenida, con cuerpo de bronce suave: armónicos que se abren al entrar."""
    tt = t(dur)
    y = np.zeros_like(tt)
    vib = 1 + 0.0022 * np.sin(2 * np.pi * 5.1 * tt) * np.clip((tt - 0.18) / 0.3, 0, 1)
    fase = 2 * np.pi * np.cumsum(f * vib) / SR
    for k in range(1, 9):
        if f * k < SR * 0.4:
            entra = 1 - np.exp(-tt / (0.018 + 0.014 * k))
            y += np.sin(k * fase) * entra * brillo ** (k - 1) * 0.62 ** (k - 1)
    n = min(len(y), int(0.09 * SR))
    y[-n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    return y * (0.75 + 0.25 * np.exp(-tt / 0.25))


def logro1(rng):
    """El más fácil: dos notas cortas."""
    y = np.zeros(1)
    for i, f in enumerate([659.26, 987.77]):
        y = poner(y, marimba(rng, f, 0.16 + 0.1 * i), i * 0.13, 0.9)
        y = poner(y, campana(f * 2, 0.3), i * 0.13, 0.16)
    return y


def logro2(rng):
    """Cuatro notas que suben y una quinta abierta."""
    y = np.zeros(1)
    for i, f in enumerate([440.0, 587.33, 739.99, 880.0]):
        y = poner(y, marimba(rng, f, 0.16), i * 0.11, 0.85)
    for f, g in [(293.66, 0.5), (587.33, 0.55), (880.0, 0.6), (1174.66, 0.75)]:
        y = poner(y, marimba(rng, f, 0.5), 0.46, g)
    y = poner(y, campana(2349.3, 0.5), 0.46, 0.1)
    return poner(y, tambor(0.4, 120, 74, 0.12), 0.46, 0.45)


def logro3(rng):
    """Una frase fría, en menor: campanas sobre una nota tenida, que recién al final se abre."""
    y = _viento(146.83, 1.75, 0.5) * 0.2
    y = poner(y, _viento(220.0, 1.75, 0.45), 0.0, 0.12)
    for i, (f, en, g) in enumerate([(587.33, 0.0, 0.8), (698.46, 0.2, 0.8), (880.0, 0.4, 0.85), (1318.51, 0.6, 0.9), (1174.66, 1.0, 0.7), (1108.73, 1.3, 0.75)]):
        y = poner(y, campana(f, 0.5), en, g * 0.62)
        y = poner(y, marimba(rng, f / 2, 0.24), en, g * 0.5)
    for f, g in [(146.83, 0.24), (293.66, 0.16), (440.0, 0.12)]:
        y = poner(y, _viento(f, 1.15, 0.55), 1.66, g)
    for f, g in [(587.33, 0.5), (880.0, 0.5), (1174.66, 0.75), (1760.0, 0.3)]:
        y = poner(y, campana(f, 0.75), 1.66, g * 0.62)
    y = poner(y, soplo(rng, 1.0, (900, 2600), (3000, 8000), 0.6), 0.7, 0.05)
    return poner(y, tambor(0.8, 92, 55, 0.24), 1.66, 0.6)


def logro4(rng):
    """El más difícil: una melodía entera, con sus acordes, su bajo y los timbales."""
    negra = 0.4
    y = np.zeros(1)
    # (nota, cuándo entra y cuánto dura, en negras)
    canto = [(293.66, 0, 0.5), (369.99, 0.5, 0.5), (440.0, 1, 1.5), (493.88, 2.5, 0.5), (440.0, 3, 1),
             (587.33, 4, 1.5), (554.37, 5.5, 0.5), (493.88, 6, 1), (659.26, 7, 1),
             (739.99, 8, 0.75), (659.26, 8.75, 0.25), (587.33, 9, 1), (659.26, 10, 1), (880.0, 11, 3)]
    for f, en, dura in canto:
        y = poner(y, _viento(f, dura * negra + 0.07, 0.95), en * negra, 0.36)
        y = poner(y, marimba(rng, f * 2, 0.16), en * negra, 0.26)
    acordes = [((146.83, 220.0, 369.99), 0, 2.5), ((196.0, 293.66, 392.0), 2.5, 1.5), ((123.47, 246.94, 369.99), 4, 2),
               ((196.0, 246.94, 392.0), 6, 1), ((110.0, 220.0, 329.63), 7, 1), ((146.83, 293.66, 440.0), 8, 2), ((110.0, 277.18, 440.0), 10, 1),
               ((146.83, 220.0, 293.66, 369.99, 587.33), 11, 3)]
    for notas, en, dura in acordes:
        for f in notas:
            y = poner(y, _viento(f, dura * negra + 0.05, 0.6), en * negra, 0.13)
    for en, g in [(0, 0.8), (2.5, 0.5), (4, 0.7), (6, 0.5), (7, 0.6), (8, 0.7), (10, 0.5), (10.5, 0.5), (10.75, 0.55), (11, 1.0)]:
        y = poner(y, tambor(0.6, 104, 66, 0.17), en * negra, g * 0.62)
    for i, f in enumerate([1174.66, 1479.98, 1760.0, 2349.3]):
        y = poner(y, campana(f, 0.6), (11 + 0.25 * i) * negra, 0.2)
    return y


def burbuja(rng):
    # el campo que se cierra: un zumbido que sube y queda vibrando
    tt = t(0.42)
    f = 220 + 420 * (1 - np.exp(-tt / 0.09))
    y = np.sin(2 * np.pi * np.cumsum(f) / SR) * loma(0.42, 0.3) * (1 + 0.25 * np.sin(2 * np.pi * 38 * tt))
    y = poner(y, np.sin(2 * np.pi * np.cumsum(f * 2.01) / SR) * loma(0.42, 0.35) * 0.3, 0, 1.0)
    y = poner(y, campana(1318.5, 0.16), 0.2, 0.35)
    return poner(y, soplo(rng, 0.3, (600, 1800), (2500, 7000), 0.4), 0.0, 0.12)


def burbuja_rota(rng):
    # el campo que cede: un chasquido de vidrio y el zumbido que se cae
    y = tic(rng, 3200, 0.9)
    y = poner(y, modos(0.3, [(1760, 1.0, 0.05), (2637, 0.6, 0.04), (3951, 0.35, 0.03)]), 0.0, 0.6)
    y = poner(y, barrido(0.3, 640, 150, 0.09), 0.01, 0.7)
    return poner(y, ruido(rng, 0.22, 2500, 9000) * caida(0.22, 0.05), 0.0, 0.25)


def senuelo(rng):
    # el aerosol: dos soplos cortos y un goteo
    y = ruido(rng, 0.16, 2200, 9000) * loma(0.16, 0.15, 0.7)
    y = poner(y, ruido(rng, 0.22, 1800, 8000) * loma(0.22, 0.12, 0.7), 0.19, 0.9)
    for i, f in enumerate([980, 760, 1150]):
        y = poner(y, modos(0.08, [(f, 1.0, 0.018)]), 0.36 + i * 0.07, 0.3)
    return y


# ---------- la sala de agricultura ----------

def _hojas(rng, dur, n, lo=1400, hi=8500):
    """Muchos roces cortos de hoja, repartidos en dur."""
    y = np.zeros(int(dur * SR))
    for _ in range(n):
        d = rng.uniform(0.03, 0.09)
        a = rng.uniform(lo, hi * 0.6)
        y = poner(y, ruido(rng, d, a, min(hi, a * 2.6)) * loma(d, 0.3), rng.uniform(0, dur - d), rng.uniform(0.2, 0.7))
    return y


def cosecha(rng):
    """Se arranca el cultivo: tallos que se quiebran, hojas, y la caja que se llena."""
    y = _hojas(rng, 0.62, 26)
    for cuando in (0.03, 0.16, 0.3):
        y = poner(y, madera(rng, rng.uniform(520, 900), 0.018, 0.7), cuando, 0.4)
    for cuando, f in ((0.4, 190), (0.49, 230), (0.6, 170)):
        y = poner(y, tambor(0.16, f, f * 0.6, 0.04), cuando, 0.5)
    return y


def muerde(rng):
    """Un bicho que mastica: crujidos cortos y húmedos."""
    y = np.zeros(1)
    cuando = 0.0
    for _ in range(6):
        cuando += rng.uniform(0.05, 0.09)
        y = poner(y, ruido(rng, 0.035, 700, 4200, -1) * caida(0.035, 0.01), cuando, rng.uniform(0.5, 1.0))
        y = poner(y, modos(0.05, [(rng.uniform(260, 420), 1.0, 0.012)]), cuando, 0.4)
    return poner(y, _hojas(rng, 0.5, 8), 0.02, 0.4)


def infesta(rng):
    """La plaga toma un cantero: algo húmedo que se extiende, con patas adentro."""
    dur = 1.05
    y = ruido(rng, dur, 120, 1300, -2) * loma(dur, 0.4, 1.2) * _borboteo(rng, dur, 9, 26, 0.6)
    cuando = 0.1
    for _ in range(18):
        cuando += rng.uniform(0.02, 0.055)
        y = poner(y, tic(rng, rng.uniform(1300, 3600), 0.6), cuando, rng.uniform(0.12, 0.3))
    tt = t(0.7)
    quejido = np.sin(2 * np.pi * np.cumsum(210 - 90 * tt / 0.7 + 14 * np.sin(2 * np.pi * 27 * tt)) / SR) * loma(0.7, 0.35)
    return poner(y, quejido, 0.2, 0.22)


def fuego(rng):
    """El soplete prende el cantero: el soplido, la llama que sube y el chisporroteo."""
    dur = 1.7
    tt = t(dur)
    env = (1 - np.exp(-tt / 0.12)) * np.where(tt < 0.8, 1.0, np.exp(-(tt - 0.8) / 0.32))
    y = ruido(rng, dur, 90, 1500, -3) * env * _borboteo(rng, dur, 6, 19, 0.45)
    y = poner(y, soplo(rng, 0.5, (400, 2600), (900, 6500), 0.3, 1.0), 0, 0.5)
    for _ in range(34):
        y = poner(y, ruido(rng, 0.012, 1800, 9500) * caida(0.012, 0.003), rng.uniform(0.12, 1.45), rng.uniform(0.15, 0.6))
    return y


def temblor(rng):
    """Algo empuja del otro lado del casco: el piso que tiembla y la chapa que cruje."""
    dur = 1.9
    tt = t(dur)
    env = loma(dur, 0.35, 1.1)
    y = ruido(rng, dur, 26, 120) * env * (0.7 + 0.3 * np.sin(2 * np.pi * 9 * tt))
    y = poner(y, ruido(rng, dur, 140, 900, -4) * env * _borboteo(rng, dur, 8, 24, 0.6), 0, 0.25)
    for cuando in (0.35, 0.82, 1.2):
        y = poner(y, chapa(rng, [(rng.uniform(90, 140), 1.0, 0.25), (rng.uniform(260, 380), 0.5, 0.16), (rng.uniform(700, 980), 0.2, 0.1)], 0.3), cuando, 0.35)
    return poner(y, _hojas(rng, 1.3, 26, 1800, 9000), 0.3, 0.25)


def coloso(rng):
    """El perforador mayor: un bramido grave con las placas que se arrastran."""
    dur = 2.6
    tt = t(dur)
    f = 62 + 20 * loma(dur, 0.3) + 3 * np.sin(2 * np.pi * 6.5 * tt) - 12 * tt / dur
    fase = 2 * np.pi * np.cumsum(f) / SR
    voz = np.sin(fase) + 0.7 * np.sin(2.01 * fase) + 0.5 * np.sin(3.02 * fase) + 0.3 * np.sin(5.05 * fase)
    env = loma(dur, 0.3, 0.9)
    y = voz * env * (0.75 + 0.25 * np.sin(2 * np.pi * 23 * tt))
    y = poner(y, ruido(rng, dur, 180, 1600, -3) * env * _borboteo(rng, dur, 14, 34, 0.6), 0, 0.55)
    cuando = 0.2
    while cuando < 2.1:                                                   # las placas contra el piso
        y = poner(y, chapa(rng, [(rng.uniform(150, 230), 1.0, 0.06), (rng.uniform(420, 640), 0.6, 0.05), (rng.uniform(1100, 1700), 0.3, 0.03)], 0.4), cuando, rng.uniform(0.2, 0.45))
        cuando += rng.uniform(0.07, 0.16)
    return y


def arbol(rng):
    """El árbol que cede: las fibras que saltan, el crujido largo y la copa que cae."""
    y = np.zeros(1)
    cuando = 0.0
    paso = 0.13
    while cuando < 1.0:                                                   # la madera se queja cada vez más seguido
        y = poner(y, madera(rng, rng.uniform(140, 420), rng.uniform(0.02, 0.05), 1.0), cuando, 0.35 + 0.4 * cuando)
        y = poner(y, ruido(rng, 0.03, 900, 7000) * caida(0.03, 0.007), cuando, 0.3)
        cuando += paso * rng.uniform(0.7, 1.2)
        paso = max(0.03, paso * 0.86)
    y = poner(y, _hojas(rng, 1.0, 60, 1200, 9000), 0.55, 0.6)
    y = poner(y, tambor(0.7, 85, 32, 0.2), 1.12, 1.3)
    y = poner(y, ruido(rng, 0.8, 60, 700, -2) * caida(0.8, 0.2), 1.12, 0.8)
    return poner(y, _hojas(rng, 0.9, 40), 1.15, 0.55)


def motor(rng):
    """El carro que arranca: el motor eléctrico que sube, las ruedas sobre el piso roto."""
    dur = 1.5
    tt = t(dur)
    env = loma(dur, 0.3, 0.8)
    f = 58 + 74 * loma(dur, 0.45, 0.7)
    fase = 2 * np.pi * np.cumsum(f) / SR
    y = (np.sin(fase) + 0.55 * np.sin(2.02 * fase) + 0.35 * np.sin(4.03 * fase) + 0.18 * np.sin(7.1 * fase)) * env * 0.7
    y = poner(y, ruido(rng, dur, 90, 900, -3) * env * _borboteo(rng, dur, 9, 22, 0.55), 0, 0.8)
    cuando = 0.15
    while cuando < 1.2:                                                   # las ruedas contra las cuadernas
        y = poner(y, chapa(rng, [(rng.uniform(110, 170), 1.0, 0.07), (rng.uniform(300, 460), 0.4, 0.05)], 0.3), cuando, rng.uniform(0.2, 0.4))
        cuando += rng.uniform(0.09, 0.17)
    return y


def grieta(rng):
    """El casco que se raja: la chapa que se abre de golpe y el aire que silba."""
    y = chapa(rng, [(118, 1.0, 0.4), (301, 0.7, 0.26), (742, 0.4, 0.16), (1630, 0.22, 0.09)], 0.7)
    for i in range(9):
        y = poner(y, chapa(rng, [(rng.uniform(420, 900), 1.0, 0.05), (rng.uniform(1500, 2800), 0.5, 0.03)], 0.6), 0.02 + i * rng.uniform(0.018, 0.04), 0.4)
    return poner(y, soplo(rng, 0.9, (900, 3800), (2600, 8200), 0.12, 1.0), 0.08, 0.6)


def vapor(rng):
    """El calor sobre el hielo: un siseo bajo que se apaga, y dos o tres gotas."""
    y = soplo(rng, 0.9, (1500, 5200), (3600, 11000), 0.1, 1.3) * 0.7
    for i in range(4):
        y = poner(y, campana(rng.uniform(1100, 2100), 0.05), 0.12 + i * rng.uniform(0.1, 0.17), 0.2)
    return y


def hielo(rng):
    """Una costra de hielo que se parte: el chasquido seco y los pedazos que caen al piso."""
    y = tambor(0.12, 260, 110, 0.03) * 0.7
    y = poner(y, ruido(rng, 0.09, 1600, 8500) * caida(0.09, 0.022), 0.0, 0.9)
    for i in range(16):
        f = rng.uniform(1900, 4600)
        y = poner(y, campana(f, rng.uniform(0.03, 0.09)), 0.03 + rng.uniform(0, 0.42) ** 1.2, rng.uniform(0.1, 0.32))
    return y


def espuma(rng):
    """La espuma de sellado: el chorro a presión, y la masa que se hincha y se pega."""
    y = soplo(rng, 0.55, (700, 3000), (2400, 9000), 0.15, 1.0) * 0.8
    dur = 0.9
    y = poner(y, ruido(rng, dur, 120, 900, -3) * loma(dur, 0.35, 0.9) * _borboteo(rng, dur, 12, 30, 0.7), 0.25, 0.9)
    for i in range(12):
        f = rng.uniform(180, 420)
        y = poner(y, barrido(0.09, f, f * 1.7, 0.03), 0.3 + i * rng.uniform(0.03, 0.06), 0.35)
    return y


def portazo(rng):
    """El perforador contra la puerta de la bodega: un golpe hondo sobre una chapa muy gruesa."""
    y = tambor(0.9, 78, 34, 0.24) * 1.3
    y = poner(y, chapa(rng, [(64, 1.0, 0.7), (151, 0.8, 0.5), (347, 0.4, 0.3), (812, 0.2, 0.14)], 0.5), 0.0, 1.0)
    return poner(y, ruido(rng, 0.5, 60, 700, -2) * caida(0.5, 0.12), 0.0, 0.7)


def radio(rng):
    """Se abre el canal de radio: un chasquido, dos tonos y un poco de estática."""
    y = ruido(rng, 0.32, 1200, 5200) * caida(0.32, 0.11) * 0.5
    tt = t(0.07)
    for i, f in enumerate((930, 1240)):
        y = poner(y, cola(np.sin(2 * np.pi * f * tt) * np.minimum(1, tt / 0.004), 12), 0.05 + 0.1 * i, 0.7)
    return y


def boveda(rng):
    """La puerta de la bóveda: los dos cerrojos, y las hojas pesadas que corren sin apuro."""
    y = np.zeros(1)
    for i, c in enumerate((0.0, 0.34)):                                   # los cerrojos
        y = poner(y, chapa(rng, [(96 + 14 * i, 1.0, 0.32), (233, 0.7, 0.2), (611, 0.3, 0.1)], 0.5), c, 0.9)
    dur = 2.1
    tt = t(dur)
    env = loma(dur, 0.25, 0.7)
    f = 41 + 7 * np.sin(2 * np.pi * 0.7 * tt)
    fase = 2 * np.pi * np.cumsum(f) / SR
    y = poner(y, (np.sin(fase) + 0.5 * np.sin(2.01 * fase) + 0.25 * np.sin(5.02 * fase)) * env, 0.7, 0.8)
    y = poner(y, ruido(rng, dur, 70, 1100, -3) * env * _borboteo(rng, dur, 7, 18, 0.4), 0.7, 0.7)
    return poner(y, tambor(0.8, 70, 31, 0.2), 2.72, 1.0)


def baliza(rng):
    """Lo que había adentro: un pulso hondo que va y viene, tres veces, y nada más."""
    y = np.zeros(1)
    for i in range(3):
        dur = 1.5
        tt = t(dur)
        env = np.sin(np.pi * np.minimum(1, tt / dur)) ** 1.5
        tono = np.sin(2 * np.pi * 110 * tt) + 0.6 * np.sin(2 * np.pi * 110.8 * tt) + 0.35 * np.sin(2 * np.pi * 220.4 * tt) + 0.16 * np.sin(2 * np.pi * 329.2 * tt)
        y = poner(y, tono * env, i * 1.15, (1.0, 0.8, 0.55)[i])
    n = len(y)
    return poner(y, filtrar(y[:n], 90, 700), 0.16, 0.35)


def empuje(rng):
    """Afuera no hay aire: un golpe que se oye por dentro del traje, sordo, y las botas que se sueltan."""
    y = tambor(0.5, 96, 40, 0.13)
    y = poner(y, ruido(rng, 0.34, 60, 420, -2) * caida(0.34, 0.09), 0.0, 0.8)
    for i in range(2):
        y = poner(y, chapa(rng, [(212, 1.0, 0.07), (530, 0.35, 0.04)], 0.15), 0.05 + 0.06 * i, 0.4)
    return y


def tiron(rng):
    """El cable que llega a su largo: el tirón seco, y el acero trenzado que queda vibrando."""
    y = tambor(0.3, 140, 62, 0.05) * 0.9
    tt = t(0.75)
    f = 188 * (1 + 0.05 * np.exp(-tt / 0.05))
    cuerda = sum(a * np.sin(2 * np.pi * np.cumsum(f * k) / SR) * np.exp(-tt / ta) for k, a, ta in ((1, 1.0, 0.2), (2.01, 0.55, 0.14), (3.04, 0.3, 0.09), (5.1, 0.16, 0.05)))
    y = poner(y, cola(cuerda), 0.012, 0.6)
    return poner(y, ruido(rng, 0.12, 1500, 5200) * caida(0.12, 0.02), 0.0, 0.25)


def giro(rng):
    """La nave entera que se da vuelta: el casco que gruñe, lo suelto que rueda, y el golpe al llegar."""
    dur = 1.7
    tt = t(dur)
    env = loma(dur, 0.6, 0.8)
    f = 34 + 26 * loma(dur, 0.62, 0.9) + 1.6 * np.sin(2 * np.pi * 5.0 * tt)
    fase = 2 * np.pi * np.cumsum(f) / SR
    y = (np.sin(fase) + 0.6 * np.sin(2.01 * fase) + 0.32 * np.sin(3.98 * fase) + 0.2 * np.sin(6.05 * fase)) * env * 0.85
    y = poner(y, ruido(rng, dur, 60, 700, -3) * env * _borboteo(rng, dur, 6, 20, 0.5), 0, 0.7)
    cuando = 0.12
    while cuando < 1.3:                                                   # las juntas que se quejan
        g = rng.uniform(190, 420)
        y = poner(y, chapa(rng, [(g, 1.0, 0.16), (g * 2.3, 0.5, 0.1), (g * 4.7, 0.22, 0.06)], 0.12), cuando, rng.uniform(0.1, 0.24))
        cuando += rng.uniform(0.12, 0.26)
    y = poner(y, tambor(0.9, 74, 30, 0.22), 1.36, 1.2)
    return poner(y, chapa(rng, [(83, 1.0, 0.4), (207, 0.6, 0.26), (561, 0.25, 0.14)], 0.4), 1.37, 0.6)


def desprende(rng):
    """El racimo que se suelta del casco: las garras que saltan de a una, y la masa que se va."""
    y = np.zeros(1)
    cuando = 0.0
    paso = 0.16
    for i in range(11):                                                   # las garras
        y = poner(y, chapa(rng, [(rng.uniform(240, 520), 1.0, 0.05), (rng.uniform(900, 1900), 0.5, 0.03)], 0.8), cuando, 0.35 + 0.04 * i)
        y = poner(y, ruido(rng, 0.05, 700, 5200) * caida(0.05, 0.012), cuando, 0.35)
        cuando += paso * rng.uniform(0.7, 1.2)
        paso = max(0.04, paso * 0.84)
    y = poner(y, tambor(0.8, 110, 36, 0.2), cuando, 1.2)
    y = poner(y, soplo(rng, 1.3, (160, 1500), (60, 480), 0.16, 0.9), cuando, 0.9)
    return poner(y, _hojas(rng, 1.0, 34, 1500, 7000), cuando + 0.05, 0.3)


def compuerta(rng):
    """La compuerta: el cerrojo, las dos hojas que se abren con un siseo, y el tope."""
    y = chapa(rng, [(132, 1.0, 0.16), (318, 0.6, 0.1), (870, 0.3, 0.05)], 0.6)
    dur = 0.62
    tt = t(dur)
    f = 92 + 60 * tt / dur
    fase = 2 * np.pi * np.cumsum(f) / SR
    y = poner(y, (np.sin(fase) + 0.45 * np.sin(3.02 * fase)) * loma(dur, 0.4, 0.6), 0.12, 0.45)
    y = poner(y, ruido(rng, dur, 1400, 7000) * loma(dur, 0.2, 0.8), 0.1, 0.22)
    y = poner(y, chapa(rng, [(88, 1.0, 0.26), (214, 0.6, 0.18), (590, 0.25, 0.09)], 0.5), 0.7, 0.9)
    return poner(y, tambor(0.4, 92, 44, 0.1), 0.7, 0.7)


def motores(rng):
    """Los motores a fondo: una subida larga, que tapa todo, y el casco que tiembla."""
    dur = 3.0
    tt = t(dur)
    env = loma(dur, 0.72, 0.9)
    f = 38 + 72 * (tt / dur) ** 1.6
    fase = 2 * np.pi * np.cumsum(f) / SR
    y = (np.sin(fase) + 0.6 * np.sin(2.01 * fase) + 0.4 * np.sin(3.03 * fase) + 0.22 * np.sin(6.1 * fase)) * env
    y = poner(y, ruido(rng, dur, 50, 900, -2) * env, 0, 1.0)
    y = poner(y, ruido(rng, dur, 700, 4200, -2) * loma(dur, 0.8, 1.6), 0, 0.3)
    cuando = 0.5
    while cuando < 2.5:
        g = rng.uniform(150, 330)
        y = poner(y, chapa(rng, [(g, 1.0, 0.1), (g * 2.6, 0.5, 0.06)], 0.3), cuando, rng.uniform(0.12, 0.3))
        cuando += rng.uniform(0.07, 0.18)
    return y


SONIDOS = {
    'giro': (giro, -5), 'desprende': (desprende, -5), 'compuerta': (compuerta, -8), 'motores': (motores, -5),
    'vapor': (vapor, -15), 'hielo': (hielo, -8),
    'empuje': (empuje, -7), 'tiron': (tiron, -9),
    'motor': (motor, -9), 'grieta': (grieta, -6), 'espuma': (espuma, -10), 'portazo': (portazo, -4),
    'boveda': (boveda, -5), 'baliza': (baliza, -9), 'radio': (radio, -15),
    'cosecha': (cosecha, -11), 'muerde': (muerde, -15), 'infesta': (infesta, -11), 'fuego': (fuego, -9),
    'temblor': (temblor, -6), 'coloso': (coloso, -5), 'arbol': (arbol, -5),
    'racha': (racha, -6), 'soldar': (soldar, -12), 'sellada': (sellada, -8), 'enjambre': (enjambre, -12),
    'anclaje': (anclaje, -13), 'alarma': (alarma, -15), 'sirena': (sirena, -11), 'laser': (laser, -13),
    'toma': (toma, -13), 'apoya': (apoya, -6), 'desliza': (desliza, -22),
    'cursor': (cursor, -20), 'menu': (menu, -15), 'confirmar': (confirmar, -13), 'cancelar': (cancelar, -15),
    'pagina': (pagina, -20),
    'tajo': (tajo, -14), 'arco': (arco, -12), 'golpe': (golpe, -5), 'golpe_fuerte': (golpe_fuerte, -3),
    'bloqueo': (bloqueo, -9), 'fallo': (fallo, -17), 'cae': (cae, -7),
    'cura': (cura, -15), 'escapa': (escapa, -14),
    'puerta': (puerta, -7), 'palanca': (palanca, -8), 'agua': (agua, -7), 'arrastre': (arrastre, -10),
    'derrumbe': (derrumbe, -6),
    'turno': (turno, -10), 'turno_vecinos': (turno_vecinos, -14), 'turno_guardia': (turno_guardia, -9),
    'victoria': (victoria, -9), 'derrota': (derrota, -10),
    'exp': (experiencia, -17), 'nivel': (nivel, -10),
    'logro1': (logro1, -11), 'logro2': (logro2, -9), 'logro3': (logro3, -8), 'logro4': (logro4, -7),
    'deshielo': (deshielo, -9), 'revienta': (revienta, -5), 'apagon': (apagon, -7),
    'burbuja': (burbuja, -13), 'burbuja_rota': (burbuja_rota, -10), 'senuelo': (senuelo, -15),
}


def terminar(y, pico_db):
    """Quita lo que no se oye, redondea el arranque y el final y lleva el pico a su lugar."""
    y = filtrar(np.concatenate([y, np.zeros(int(0.02 * SR))]), 30, 10500, orden=2)
    umbral = np.max(np.abs(y)) * 10 ** (-60 / 20)
    vivos = np.nonzero(np.abs(y) > umbral)[0]
    y = y[:min(len(y), vivos[-1] + int(0.03 * SR))]
    n = int(0.0008 * SR)
    y[:n] *= np.linspace(0, 1, n)
    m = min(len(y), int(0.025 * SR))
    y[-m:] *= np.cos(np.linspace(0, np.pi / 2, m)) ** 2
    return y / np.max(np.abs(y)) * 10 ** (pico_db / 20)


def sintetizar(nombre):
    fn, pico = SONIDOS[nombre]
    return terminar(fn(np.random.default_rng(zlib.crc32(nombre.encode()))), pico)


def guardar(ruta, y):
    datos = np.round(np.clip(y, -1, 1) * 32767).astype('<i2')
    with wave.open(ruta, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(datos.tobytes())


def main(args):
    if '--lista' in args:
        print('\n'.join(SONIDOS))
        return
    salida = SALIDA
    if '--a' in args:
        i = args.index('--a')
        salida = args[i + 1]
        args = args[:i] + args[i + 2:]
    nombres = args or list(SONIDOS)
    os.makedirs(salida, exist_ok=True)
    for nombre in nombres:
        if nombre not in SONIDOS:
            sys.exit('no hay un sonido "%s" (ver --lista)' % nombre)
        y = sintetizar(nombre)
        guardar(os.path.join(salida, nombre + '.wav'), y)
        rms = 20 * np.log10(np.sqrt(np.mean(y ** 2)) + 1e-9)
        print('%-14s %5.2f s   pico %6.1f dB   rms %6.1f dB' % (nombre, len(y) / SR, 20 * np.log10(np.max(np.abs(y))), rms))


if __name__ == '__main__':
    main(sys.argv[1:])
