def find_duplicates(list_a, list_b):
    """Return items found in both lists, in list A order, without repeats."""
    result = []
    for item in list_a:
        if item in list_b and item not in result:
            result.append(item)
    return result


if __name__ == "__main__":
    print(find_duplicates([1, 2, 3, 5, 6, 8, 9], [3, 2, 1, 5, 6, 0]))
