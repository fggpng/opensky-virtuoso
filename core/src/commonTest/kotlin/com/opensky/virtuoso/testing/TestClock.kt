package com.opensky.virtuoso.testing

import com.opensky.virtuoso.control.OffsetAstroClock
import com.opensky.virtuoso.platform.epochMillisNow

/** 2026-11-23 05:00 UTC: noche cerrada en Chihuahua (sitio de las pruebas), con el Sol muy bajo. */
const val TEST_NIGHT_EPOCH_MS = 1795410000000L

/**
 * Reloj astronómico de las pruebas de la montura: el cielo de [TEST_NIGHT_EPOCH_MS] avanzando en
 * tiempo real. Con el reloj del sistema, las estrellas elegidas y el Sol dependían de la hora a la
 * que corría la prueba, y de día fallaba.
 */
fun nightClock(): OffsetAstroClock = OffsetAstroClock(offsetMillis = TEST_NIGHT_EPOCH_MS - epochMillisNow())
