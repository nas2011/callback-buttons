// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by an MIT-style license that can be found
// in the LICENSE file.

import expect show *
import gpio

import ..src.callback-buttons

class FakePin extends gpio.VirtualPin:
  value/int := ?

  constructor .value:
    super:: null

  wait-for expected/int -> none:
    while value != expected: sleep --ms=1

  /** Presses the button $count times. */
  click count/int --pressed/int -> none:
    count.repeat:
      value = pressed
      sleep --ms=40
      value = 1 - pressed
      sleep --ms=40

main:
  with-timeout --ms=5000:
    test --active-low
    test --no-active-low

test --active-low/bool:
  pressed := active-low ? 0 : 1
  pin := FakePin (1 - pressed)
  button := active-low
      ? CallbackButton.from-pin pin --active-low
      : CallbackButton.from-pin pin
  [1, 2, 3].do: | count/int |
    task:: pin.click count --pressed=pressed
    expect-equals count (button.count-presses --double-ms=150)
