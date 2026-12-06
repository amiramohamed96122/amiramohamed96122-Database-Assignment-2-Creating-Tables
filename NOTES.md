# BidNile – Notes

## 1. The Four Schemas

- **Geography:** Contains Country and City because they represent geographical information.
- **Identity:** Contains Member, Wallet, and Employee because they represent users and their accounts.
- **Inventory:** Contains Warehouse, Category, Item, and ItemPhoto because they represent stored products and their classification.
- **Trading:** Contains Auction, Bid, and AuctionFollow because they represent auction activities.

The AuctionFollow table is transferred to the Marketing schema in Task 3.12.

## 2. Relationship Types

- **1:1:** Member and Wallet. MemberId is the primary key and foreign key in Wallet.
- **1:N:** Country and City. One country has many cities.
- **M:N:** Member and Auction through Bid and AuctionFollow.
- **Recursive:** Member invites another Member; Category has a parent Category.
- **Circular:** Warehouse and Employee. Employees work in warehouses, and employees manage warehouses.
- **Weak Entity:** ItemPhoto depends on Item and uses a composite primary key (ItemId, Position).

## 3. Data Type Decisions

- **GUID for Members:** The mobile application generates globally unique member IDs before sending requests to the server.
- **BIGINT for Bids:** The expected number of bids exceeds the INT maximum of 2,147,483,647.
- **FLOAT for GPS:** GPS coordinates are approximate measurements with many decimal places.
- **DECIMAL for Money:** It provides exact fixed-point precision and avoids floating-point rounding errors.
- **DATETIMEOFFSET for Auctions:** Auction times must preserve the local time-zone offset.

## 4. Why Can't the Circular Relationship Be Created Inside CREATE TABLE?

Because each referenced table must exist when its foreign key is created. The two tables reference each other, so we create both tables first and add the foreign keys later using ALTER TABLE.

## 5. Data Insertion Order

1. Country
2. City
3. Warehouse
4. Member
5. Wallet
6. Employee
7. Assign warehouse managers
8. Category
9. Item
10. ItemPhoto
11. Auction
12. Bid
13. AuctionFollow

This order respects the foreign key dependencies.

## 6. Errors in Tasks 3.6 and 3.11

- **Task 3.6:** The MaxItems CHECK constraint depends on the column being altered. I dropped the constraint, changed the column to SMALLINT, and recreated the CHECK constraint.

- **Task 3.11:** The IsVerified column had a Default Constraint. I dropped the Default Constraint before dropping the column.

## 7. LeetCode 238 Hand Trace ##  Product of Array Except Self

Input: [1, 2, 3, 4]

Prefix: [1, 1, 2, 6]

Suffix: [24, 12, 4, 1]

Output: [24, 12, 8, 6]


## Problem
Given an integer array nums, return an array answer
where answer[i] is the product of all elements
except nums[i].

Division is not allowed.

## Example

Input:
[1, 2, 3, 4]

Output:
[24, 12, 8, 6]

## 5.1 Prefix and Suffix Arrays

Prefix values:
[1, 1, 2, 6]

Suffix values:
[24, 12, 4, 1]

Final calculation:

Index 0: 1 * 24 = 24
Index 1: 1 * 12 = 12
Index 2: 2 * 4 = 8
Index 3: 6 * 1 = 6

Output:
[24, 12, 8, 6]

Time Complexity: O(n)
Space Complexity: O(n)

## 5.2 Optimized Solution

The output array stores prefix products.

Then, a single suffix variable is used
to multiply each position by its suffix product.

No additional prefix or suffix arrays are created.

Time Complexity: O(n)
Space Complexity: O(1) extra space
(Output array is not counted).
