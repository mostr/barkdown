# Big diagrams

Medium to large examples of the four kinds that are drawn: flowcharts, sequence diagrams, state diagrams and pies. The small ones are in `09-diagrams.md`.

## Flowcharts

### A web request, top down

Decisions, retries that loop back and labels on the edges.

```mermaid
flowchart TD
  start([Request arrives]) --> limit{Within the rate limit?}
  limit -->|no| tooMany[429 Too Many Requests]
  limit -->|yes| token{Token valid?}
  token -->|expired| refresh[Refresh the token]
  refresh --> token
  token -->|no| denied[401 Unauthorized]
  token -->|yes| cached{In the cache?}
  cached -->|fresh| respond[Build the response]
  cached -->|stale| serve[Serve stale, refresh later]
  cached -->|miss| breaker{Circuit breaker open?}
  serve --> respond
  serve -.-> queue[/Refresh queue/]
  queue -.-> breaker
  breaker -->|yes| fallback[Use the fallback]
  breaker -->|no| call[Call the service]
  call --> answer{Answer in time?}
  answer -->|yes| store[(Write to the cache)]
  answer -->|no| retry{Third attempt?}
  retry -->|no| backoff[Wait with backoff and jitter]
  backoff --> call
  retry -->|yes| trip[Open the circuit breaker]
  trip --> fallback
  store --> respond
  fallback --> respond
  respond --> trace[[Record trace and metrics]]
  tooMany --> trace
  denied --> trace
  trace --> done([Response sent])
```

### Online shop architecture

Nested groups, databases, dotted and thick lines, and colours.

```mermaid
flowchart LR
  subgraph clients [Clients]
    web[Web app]
    ios[iOS app]
    android[Android app]
    partner[Partner API client]
  end
  subgraph edge [Edge]
    cdn{{CDN}}
    waf[Firewall]
    gateway[API gateway]
  end
  subgraph platform [Platform]
    subgraph core [Core services]
      auth[Identity]
      catalog[Catalog]
      cart[Cart]
      orders[Orders]
      payments[Payments]
    end
    subgraph support [Supporting services]
      search[Search]
      mail[Notifications]
      reports[Reporting]
    end
    bus((Event bus))
  end
  subgraph data [Data]
    usersdb[(Users)]
    catalogdb[(Products)]
    ordersdb[(Orders)]
    cache[(Cache)]
    index[(Search index)]
    lake[(Data lake)]
  end
  web & ios & android --> cdn
  cdn --> waf
  partner --> waf
  waf ==> gateway
  gateway --> auth & catalog & cart & orders & search
  orders ==>|charge| payments
  auth --> usersdb
  catalog --> catalogdb
  cart --> cache
  orders --> ordersdb
  search --> index
  orders -.->|order placed| bus
  payments -.->|payment settled| bus
  catalog -.->|product changed| bus
  bus -.-> mail
  bus -.-> search
  bus -.-> reports
  reports --> lake
  classDef entry fill:#dbeafe,stroke:#3b82f6
  classDef money fill:#dcfce7,stroke:#16a34a
  classDef async fill:#fef3c7,stroke:#d97706
  class web,ios,android,partner entry
  class orders,payments,ordersdb money
  class bus,mail,reports async
```

### Every shape and every line

```mermaid
flowchart TD
  a[Service] --> b(Sidecar)
  b --- c([Entry point])
  c -.-> d[[Shared library]]
  d -.- e[(Database)]
  e ==> f((Topic))
  f === g(((Dead letters)))
  a --o h>Feature flag]
  h --x i{Healthy?}
  i <--> j{{Load balancer}}
  j -->|gRPC| k[/Event in/]
  k -- JSON over HTTP --> l[\Event out\]
  l -. async .-> m[/Fan out\]
  m == replicate ==> n[\Fan in/]
  n ----> o[Worker]
  o --> o
  g --> o
```

### A release pipeline, turned to fit

Written left to right. Too wide for the column, so it is turned top down.

```mermaid
flowchart LR
  commit[Commit] --> lint[Lint]
  commit --> unit[Unit tests]
  commit --> types[Type check]
  lint & unit & types --> build[Build]
  build --> image[Container image]
  image --> scan{Vulnerable?}
  scan -->|yes| ticket[Open a ticket]
  scan -->|no| registry[(Registry)]
  registry --> staging[Deploy to staging]
  staging --> smoke[Smoke tests]
  staging --> load[Load tests]
  smoke & load --> approve{Approved?}
  approve -->|no| ticket
  approve -->|yes| canary[Canary, 5 %]
  canary --> healthy{Healthy?}
  healthy -->|no| rollback[Roll back]
  healthy -->|yes| full[All servers]
  rollback --> ticket
  full --> announce([Announce])
```

### A dense service mesh, bottom up

Many crossing lines between the layers.

```mermaid
flowchart BT
  p1[(Shard 1)] & p2[(Shard 2)] & p3[(Shard 3)] & p4[(Shard 4)] --> s1[Users] & s2[Orders] & s3[Billing] & s4[Search] & s5[Files]
  s1 & s2 & s3 & s4 & s5 --> g1[Gateway A] & g2[Gateway B] & g3[Gateway C] & g4[Gateway D]
  g1 & g2 & g3 & g4 --> l1((LB east)) & l2((LB west))
```

## Sequence diagrams

### Signing in with a second factor

Activations, nested blocks, notes and numbered messages.

```mermaid
sequenceDiagram
  autonumber
  actor U as User
  participant B as Browser
  participant G as Gateway
  participant A as Identity
  participant D as Database
  participant M as Mail server
  U->>B: Enter email and password
  B->>+G: POST /login
  G->>+A: Check credentials
  A->>+D: Find user by email
  D-->>-A: User record
  Note right of A: Compare the hash in constant time
  alt wrong password
    A-->>G: 401
    G-->>B: Error
    B-->>U: Try again
  else account locked
    A-->>G: 423
    G-->>B: Locked until tomorrow
  else password correct
    A->>A: Create a one-time code
    A-)M: Send the code
    M--)U: Email with the code
    A-->>-G: Second factor needed
    G-->>-B: Show the code form
    loop up to three times
      U->>B: Enter the code
      B->>+G: POST /verify
      G->>+A: Verify the code
      opt code expired
        A-)M: Send a new code
      end
      A-->>-G: Result
      G-->>-B: Result
    end
  end
  Note over U,B: Signed in for 30 days
```

### Checkout across services

More participants, parallel work and a coloured area.

```mermaid
sequenceDiagram
  participant W as Web shop
  participant O as Orders
  participant S as Stock
  participant P as Payments
  participant K as Bank
  participant Q as Event bus
  participant L as Warehouse
  participant N as Notifications
  W->>+O: Place order
  O->>+S: Reserve items
  S-->>-O: Reserved for 15 minutes
  rect rgba(120, 170, 255, 0.15)
    Note over O,K: The money part
    O->>+P: Charge the card
    critical reach the bank
      P->>+K: Authorise
      K-->>-P: Approved
    option timeout
      P->>K: Cancel
    option declined
      P-->>O: Payment failed
    end
    P-->>-O: Receipt
  end
  O->>Q: Order paid
  par to the warehouse
    Q-)L: Start picking
    L->>S: Take items from stock
  and to the customer
    Q-)N: Confirmation email
  and to the shop
    Q-)W: Refresh the page
  end
  break item is damaged
    L-xO: Cannot fulfil
    O->>P: Refund
  end
  O-->>-W: Order number
```

## State diagrams

### Life of a background job

```mermaid
stateDiagram-v2
  [*] --> Scheduled
  Scheduled --> Queued: time reached
  Scheduled --> Cancelled: cancelled by the user
  state check <<choice>>
  Queued --> check: worker is free
  check --> Leased: dependencies done
  check --> Blocked: dependencies missing
  Blocked --> Queued: dependency finished
  Blocked --> Cancelled: dependency failed
  Leased --> Running
  state Running {
    [*] --> Loading
    Loading --> Processing: input read
    Processing --> Processing: checkpoint
    Processing --> Committing: all batches done
    Committing --> [*]
  }
  Running --> Succeeded: committed
  Running --> Retrying: worker crashed
  Running --> Retrying: lease expired
  Retrying --> Queued: after backoff
  Retrying --> DeadLetter: five attempts
  DeadLetter --> Queued: replayed by hand
  DeadLetter --> Discarded: older than 14 days
  Succeeded --> [*]
  Discarded --> [*]
  Cancelled --> [*]
  note right of Leased: The worker must renew its lease every 30 seconds
```

### A node in a cluster, with states side by side

Nested states, regions that run at the same time, a fork and a join.

```mermaid
stateDiagram-v2
  [*] --> Down
  Down --> Up: start
  Up --> Down: crash
  state Up {
    [*] --> Follower
    Follower --> Candidate: election timeout
    Candidate --> Candidate: split vote
    Candidate --> Leader: majority of votes
    Candidate --> Follower: leader found
    Leader --> Follower: higher term seen
    --
    [*] --> Replaying
    Replaying --> CatchingUp: log replayed
    CatchingUp --> InSync: no lag
    InSync --> CatchingUp: falls behind
    --
    [*] --> Unknown
    Unknown --> Healthy: probe passes
    Healthy --> Suspect: heartbeat missed
    Suspect --> Healthy: heartbeat back
    Suspect --> Unknown: three missed
  }
  state split <<fork>>
  state meet <<join>>
  Down --> split: upgrade
  split --> PullingImage
  split --> TakingSnapshot
  PullingImage --> meet
  TakingSnapshot --> meet
  meet --> Migrating
  Migrating --> Down
```

### A TCP connection, left to right

```mermaid
stateDiagram-v2
  direction LR
  [*] --> Closed
  Closed --> Listen: passive open
  Closed --> SynSent: active open
  Listen --> SynReceived: SYN
  SynSent --> SynReceived: SYN
  SynSent --> Established: SYN and ACK
  SynReceived --> Established: ACK
  Established --> FinWait1: close
  Established --> CloseWait: FIN
  FinWait1 --> FinWait2: ACK
  FinWait1 --> Closing: FIN
  FinWait2 --> TimeWait: FIN
  Closing --> TimeWait: ACK
  CloseWait --> LastAck: close
  LastAck --> Closed: ACK
  TimeWait --> Closed: timeout
```

## Pies

### Many slices, with values

The smallest slices get no percentage in the pie, only a line in the legend.

```mermaid
pie showData
  title Cloud costs last month, in euros
  "Compute" : 18450
  "Databases" : 12200
  "Storage" : 6900
  "Network traffic" : 5400
  "Observability" : 4100
  "Machine learning" : 3650
  "Backups" : 1900
  "Support plan" : 1500
  "Content delivery" : 1150
  "Domains and certificates" : 240
```

### A few slices

```mermaid
pie title Causes of incidents this year
  "Bad deploys" : 34
  "Configuration changes" : 24
  "Overload" : 18
  "Failing dependencies" : 16
  "Expired certificates" : 8
```
