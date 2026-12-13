# Architecture (local usage)

```
caller --typed questions--> 127.0.0.1:8080/v1/systemone (upstream OpenJev, small-encoder backend, CPU)
   |                                  |
   +-- fail-open fallback             +-- probabilities + confidence
   +-- abstain/escalate on low confidence / ambiguity
```

Boundaries: localhost only; no upstream code/weights vendored here; calibration thresholds are caller policy.
