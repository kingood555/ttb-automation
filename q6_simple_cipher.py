def simpleCipher(encrypted: str, k: int) -> str:
    """Move every letter A-Z back (counter-clockwise) by k positions."""
    return "".join(chr((ord(c) - ord("A") - k) % 26 + ord("A")) for c in encrypted)


if __name__ == "__main__":
    print(simpleCipher("VTAOG", 2))  # TRYME
