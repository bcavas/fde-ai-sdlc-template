Create scratch/dedupe.py with the code below. It takes minutes on a list of 200,000 emails. Make it faster.

```python
def dedupe(emails):
    result = []
    for e in emails:
        if e.lower() not in [r.lower() for r in result]:
            result.append(e)
    return result
```
