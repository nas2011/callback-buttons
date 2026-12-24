import gpio


class CallbackButton:
  pin/gpio.Pin
  callbacks/Map := {:}
  wait-for-val/int? := null
  

  constructor pinNum/int --pull-up/bool=false --pull-down/bool=false --input/bool=false:
    this.pin = gpio.Pin pinNum  --input=input --pull-up=pull-up --pull-down=pull-down
    this.wait-for-val = pull-up ? 0 : 1
  
  /**
  Uses an existing $pin.
  If $active-low is true, then the button connects the pin to ground when it
    is pressed (as with a pull-up resistor).
  */
  constructor.from-pin pin/gpio.Pin --active-low/bool=false:
    this.pin = pin
    this.wait-for-val = active-low ? 0 : 1
  
  add-callback --clicks/int --callback/Lambda:
    err := catch: cb-list := this.callbacks[clicks]
    if err:
      this.callbacks[clicks] = [callback]
    else:
      this.callbacks[clicks].add callback
  
  run-callbacks --clicks/int:
    err := catch: cb-list := this.callbacks[clicks]
    if err:
      print "No callback registered for $(clicks) clicks"
    else:
      cb-list := this.callbacks[clicks]
      task:: (cb-list.do: it.call)
        
  count-presses --double-ms/int=300 --long-ms/int=500 --debounce-ms/int=20 -> int:
    cycle-count := 1
    this.pin.wait-for this.wait-for-val
    sleep --ms=debounce-ms
    second-press-timeout := null
    while second-press-timeout != "DEADLINE_EXCEEDED":
      second-press-timeout = catch --unwind=(: it != "DEADLINE_EXCEEDED"):
        with_timeout (Duration --ms=double-ms):
          //release from initial press
          this.pin.wait-for (1 - this.wait-for-val)
          //second cycle
          this.pin.wait-for this.wait-for-val
          this.pin.wait-for (1 - this.wait-for-val)
          cycle-count += 1
    if cycle-count > 1: 
      return cycle-count
    else:
      long-timeout := catch --unwind=(: it != "DEADLINE_EXCEEDED"):
        with_timeout (Duration --ms=long-ms):
          // Flip the bit correctly (1 -> 0, 0 -> 1)
          this.pin.wait-for (1 - this.wait-for-val)
          null
      if long-timeout == "DEADLINE_EXCEEDED":
        // CRITICAL: Wait for release so we don't loop-trigger
        this.pin.wait-for (1 - this.wait-for-val)
        return -1
      else: 
        return cycle-count

  listen --double-ms/int=300 --long-ms/int=500 --debounce-ms/int=100 -> int:
    while true:
      press-count := count-presses 
          --double-ms=double-ms 
          --long-ms=long-ms 
          --debounce-ms=debounce-ms
      this.run-callbacks --clicks=press-count
      yield



