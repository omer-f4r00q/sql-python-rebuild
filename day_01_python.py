'''Drill 1 — Clean & Deduplicate Messy Text (strings, lists, sets):
Given raw_tags = [" Python ", "sql", "PYTHON", "Excel ", "sql", "", None, " Power BI"], 
write a function clean_tags(tags) that handles None, strips spaces, lowercases everything, drops blanks, and returns a sorted list of unique tags.'''

raw_tags = [" Python ", "sql", "PYTHON", "Excel ", "sql", "", None, " Power BI"]

def clean_tags(tags):
    cleaned_tags = set()
    for tag in tags:
        if tag:
            cleaned = tag.strip().lower()
            if cleaned:
                cleaned_tags.add(cleaned)
    return sorted(cleaned_tags)

print(clean_tags(raw_tags))

'''Drill 2 — Frequency Counter (dicts, .get()):
Given orders = ["produce", "dairy", "produce", "bakery", "dairy", "produce"],
 build a dictionary counting each item ({"produce": 3, ...}) using pure loops and .get()—no collections.Counter.'''

orders = ["produce", "dairy", "produce", "bakery", "dairy", "produce"]
def freq_counter(x):
    freq_dict = {}
    for order in x:
           freq_dict[order] = freq_dict.get(order, 0) + 1
    return freq_dict

print(freq_counter(orders))

'''Drill 3 — Safe Dirty-Data Parsing (dicts, try/except):
Given:
records = [{"id": 1, "total": "45.50"}, {"id": 2, "total": "bad_data"}, {"id": 3, "total": "12.00"}]
Loop through them, safely convert total to float inside try / except ValueError (print a warning and skip "bad_data" instead of crashing), and print the valid sum (57.5).'''

records = [{"id": 1, "total": "45.50"}, {"id": 2, "total": "bad_data"}, {"id": 3, "total": "12.00"}]

records_sum = 0
for record in records:
    try:
        val = float(record["total"])
        records_sum += val
    except ValueError:
        print(f"Warning: Record with id as {record["id"]} couldn't convert to float because of ValueError")
print(records_sum)


'''Drill 4 — List Comprehension:
In one line using a list comprehension, square only the even numbers from nums = [1, 2, 3, 4, 5, 6, 7, 8] → [4, 16, 36, 64].'''
nums = [1, 2, 3, 4, 5, 6, 7, 8]
even_squares = [num**2 for num in nums if num % 2 == 0 ]
print(even_squares)

"""Drill 5 — Safe Lookup Join (KeyError protection):
Given prices = {"apple": 2.0, "milk": 3.5, "bread": 1.5} and cart = [("apple", 3), ("milk", 2), ("unmapped_sku", 1)], calculate the total bill safely while skipping/logging "unmapped_sku" without a KeyError crash."""
prices = {"apple": 2.0, "milk": 3.5, "bread": 1.5}
cart = [("apple", 3), ("milk", 2), ("unmapped_sku", 1)]
total = 0
for item, quantity in cart:
    price = prices.get(item)
    if price is None:
        print(f"Warning: Couldn't find the price of '{item}' item")
        continue
    total += (price * quantity)
    print(total)
