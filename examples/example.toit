import gpio
import ..src.callback_buttons show CallbackButton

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