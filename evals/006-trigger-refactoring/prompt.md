Create scratch/report.py with the code below, then clean it up so it is easier to read and change, without changing what it does.

```python
def r(d, f):
    s = ""
    t = 0
    for x in d:
        if f == True:
            if x["s"] == "paid":
                s = s + x["n"] + ": " + str(x["a"]) + "\n"
                t = t + x["a"]
        else:
            if x["s"] != "paid":
                s = s + x["n"] + ": " + str(x["a"]) + "\n"
                t = t + x["a"]
    s = s + "TOTAL: " + str(t)
    return s
```
