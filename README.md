# Callback Buttons for Toit

A simple Toit package to handle button press patterns (single, multiple, or long presses) and trigger registered callback functions.

## Features

- **Multi-click detection**: Register callbacks for single, double, triple, or more clicks.
- **Long press detection**: Register a callback for when a button is held down.
- **Asynchronous**: Callbacks are executed in their own tasks, ensuring the listener remains responsive.
- **Simple API**: Easy to set up with GPIO pins.


## Usage

### Basic Example

```toit
import gpio
import callback_buttons show CallbackButton

main:
  // Initialize a button on pin 4 with a pull-down resistor
  button := CallbackButton 4 --input --pull-down

  // Register a single click callback
  button.add-callback --clicks=1 --callback=(:: 
    print "Single press detected!"
  )

  // Register a double click callback
  button.add-callback --clicks=2 --callback=(:: 
    print "Double press detected!"
  )

  // Register a long press callback (use -1 for long press)
  button.add-callback --clicks=-1 --callback=(:: 
    print "Long press detected!"
  )

  // Start listening for button presses in a separate task
  task:: button.listen
```

### API Reference

#### `CallbackButton`

##### `constructor pinNum/int --pull-up/bool=false --pull-down/bool=false --input/bool=false`
Creates a new `CallbackButton` on the specified GPIO pin number.

##### `constructor.from-pin pin/gpio.Pin --active-low/bool=false`
Creates a new `CallbackButton` from an existing `gpio.Pin` object.
- `active-low`: Whether the pin is low when the button is pressed, as with a pull-up resistor.

##### `add-callback --clicks/int --callback/Lambda`
Registers a callback function for a specific number of clicks.
- `clicks`: The number of clicks to trigger the callback. Use `-1` for a long press.
- `callback`: A `Lambda` to be executed. Multiple callbacks can be registered for the same click count.

##### `listen --double-ms/int=300 --long-ms/int=500 --debounce-ms/int=100`
An infinite loop that monitors the button and triggers callbacks. Usually run in a separate task.
- `double-ms`: The maximum time between clicks to count as a multi-click pattern.
- `long-ms`: The minimum time the button must be held to count as a long press.
- `debounce-ms`: Debounce time to prevent false triggers.

## How it Works

The `listen` method uses `count-presses` to determine the press pattern:
1. It waits for the pin to transition to the active state.
2. It then checks if the button is released within `long-ms`.
3. If it's released quickly, it waits up to `double-ms` for another press.
4. If another press occurs, the cycle count increases and it waits again.
5. Once no more presses are detected within the timeout, or a long press is confirmed, it returns the count.
6. `run-callbacks` is then called, which spawns a new task for each registered callback matching the count.
