Create scratch/slug.py containing exactly this function, then write thorough unit tests for it in scratch/test_slug.py (pytest style).

```python
import re

def slugify(text, max_len=50):
    text = text.strip().lower()
    text = re.sub(r"[^a-z0-9]+", "-", text).strip("-")
    return text[:max_len].rstrip("-")
```
