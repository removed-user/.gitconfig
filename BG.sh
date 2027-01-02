# Set terminal background to various ANSI 256 slate tones
bg_slate60()  { printf '\033[48;5;60m'; }   # Closest to Slate Gray (#5f5f87)
bg_slate103() { printf '\033[48;5;103m'; }  # Lighter Slate Gray (#8787af)
bg_slate66()  { printf '\033[48;5;66m'; }   # Teal-Tinted Slate (#5f8787)
bg_slate23()  { printf '\033[48;5;23m'; }   # Dark Slate Gray (#005f5f)
bg_slate61()  { printf '\033[48;5;61m'; }   # Slate Blue (#5f5faf)
bg_slate62()  { printf '\033[48;5;62m'; }   # Brighter Slate Blue (#5f5fd7)

# Reset background (and all attributes) back to terminal default
bg_reset()    { printf '\033[0m'; }
