# Two days in the Tatras

![Morning over the ridge](tatras.png)

Meet at the **bus stop at 6:20**, walk in through the valley and sleep at the hut. The [weather page](https://example.com/weather) says *dry until Sunday noon*. ☀️

## Plan

| Day | Route | Distance | Up |
|:--|:--|--:|--:|
| Saturday | Valley to the hut | 14.2 km | 980 m |
| Sunday | Ridge and back | 11.6 km | 640 m |

> The hut takes cash only, and the kitchen closes at 20:00.

## Before we go

- [x] Book the hut
- [ ] Print the map
- [ ] Tell somebody where we are going

## Sunday

```mermaid
flowchart LR
  A[Hut] --> B{Dry at 7:00?}
  B -->|yes| C[Ridge]
  B -->|no| D[Valley]
  C --> E([Bus stop])
  D --> E
```

```shell
# Before leaving the hut
curl "wttr.in/Zakopane?format=3"
```
