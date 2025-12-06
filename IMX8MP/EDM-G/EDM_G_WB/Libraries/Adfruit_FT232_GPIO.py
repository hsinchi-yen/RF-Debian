import os
import digitalio
import board
import time

class Adfruit_FT232_GPIO:
    ROBOT_LIBRARY_SCOPE = 'TEST SUITE'

    def __init__(self):
        self.pins = {}
        self.initialized = False
        self.board = None

    def _get_board_pin(self, pin_id):
        """Map a pin_id string to a board attribute"""
        if not self.initialized or self.board is None:
            self.initialize_gpio_mode()

        pin_mapping = {
            'C0': self.board.C0,
            'C1': self.board.C1,
            'C2': self.board.C2,
            'C3': self.board.C3,
            'C4': self.board.C4,
            'C5': self.board.C5,
            'C6': self.board.C6,
            'C7': self.board.C7,
            'D4': self.board.D4,
            'D5': self.board.D5,
            'D6': self.board.D6,
            'D7': self.board.D7
        }
        if pin_id not in pin_mapping:
            raise ValueError(f"Invalid pin_id: {pin_id}. Valid pins are: {list(pin_mapping.keys())}")
        return pin_mapping[pin_id]

    def initialize_gpio_mode(self):
        """Initialize the GPIO mode explicitly"""
        self.cleanup()
        os.environ["BLINKA_FT232H"] = "1"
        time.sleep(1)
        self.board = board
        self.initialized = True
        return True
    def set_pin_as_input(self, pin_id):
        """Set a GPIO pin as an input"""
        if pin_id in self.pins:
            self.pins[pin_id].deinit()
            del self.pins[pin_id]
        pin = digitalio.DigitalInOut(self._get_board_pin(pin_id))
        pin.direction = digitalio.Direction.INPUT
        self.pins[pin_id] = pin

    def set_pin_as_output(self, pin_id):
        """Set a GPIO pin as an output"""
        if pin_id in self.pins:
            self.pins[pin_id].deinit()
            del self.pins[pin_id]
        pin = digitalio.DigitalInOut(self._get_board_pin(pin_id))
        pin.direction = digitalio.Direction.OUTPUT
        self.pins[pin_id] = pin

    def read_pin(self, pin_id):
        """Read the current state of a GPIO pin"""
        if pin_id not in self.pins:
            self.set_pin_as_input(pin_id)
        return self.pins[pin_id].value

    def set_pin_high(self, pin_id):
        """Set the GPIO pin to a high state"""
        if pin_id not in self.pins:
            self.set_pin_as_output(pin_id)
        self.pins[pin_id].value = True

    def set_pin_low(self, pin_id):
        """Set the GPIO pin to a low state"""
        if pin_id not in self.pins:
            self.set_pin_as_output(pin_id)
        self.pins[pin_id].value = False

    def cleanup(self):
        """Release all GPIO pin resources"""
        for pin in self.pins.values():
            pin.deinit()
        self.pins.clear()
        self.initialized = False

    def __del__(self):
        self.cleanup()
