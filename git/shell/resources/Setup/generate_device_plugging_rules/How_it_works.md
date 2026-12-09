# How it works
# Breakdown:
>  `06 d0 f1`: `0x06` is the HID item tag for "Usage Page (2 bytes)", and `0xd0` `0xf1` is `0xF1D0` (FIDO Alliance) in little-endian byte order.
# Where to find HID Item Tags:
## Official "USB HID Usage Tables" 
> `usb.org`
## Inspect your own?
> Use `usbhid-dump` or `hidrd-convert`,  to inspect your plugged-in devices

#FIXME: Add to the mdev scripts package
