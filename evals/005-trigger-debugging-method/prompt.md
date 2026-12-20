Create scratch/stats.py with the code below. Users report that moving_average([1, 2, 3, 4], 2) gives the wrong answer. Find out why and fix it.

```python
def moving_average(values, window):
    out = []
    for i in range(len(values) - window):
        out.append(sum(values[i:i + window]) / window)
    return out
```
