# Reporting catalog

Use the seven areas to organize [family coverage](coverage.md). Each family belongs to one area. Only `01`–`42` receive coverage states.

For each finding choose the primary family from the supported cause. Its area owns the finding. Retain other evidenced family references. Add applicable category IDs and names from the tables below. Their listed families are possible associations, never automatic assignments. A category may cross areas. Require at least one supported in-scope family from its row. Leave unsupported categories off. Keep an unmapped issue visible and mark coverage Partial.

A category adds no scope, finding, coverage row or verdict. For example, one unauthorized shared document may have primary family `14` in A, secondary family `28` and category `T16` in F. Count it once in A. Keep its classification with the stable ID through handoff, publication and retest.

## A · Identity and access

Families 10, 11, 12, 13, 14, 15, 16

| ID | Category | Related families |
|---|---|---|
| T01 | Account lifecycle security | 10, 11, 15 |
| T02 | Account linking and identity changes | 10, 11, 13 |
| T03 | Delegation and privileged support | 14, 15, 39 |

## B · Input and execution boundaries

Families 01, 02, 03, 24, 25, 26, 41

| ID | Category | Related families |
|---|---|---|
| T04 | User-defined rules and expressions | 01, 15, 37 |
| T05 | API and data contract evolution | 19, 24, 26 |
| T06 | Plugin and sandbox isolation | 01, 37, 38, 41 |

## C · Browser and HTTP security

Families 05, 06, 07, 08, 09, 30, 31

| ID | Category | Related families |
|---|---|---|
| T07 | Third-party browser content | 06, 07, 32, 38 |
| T08 | Hybrid applications and embedded browsers | 07, 08, 09 |
| T09 | Domain and origin lifecycle | 07, 30, 35, 37 |

## D · APIs, integrations and messaging

Families 04, 19, 20, 21, 22, 23

| ID | Category | Related families |
|---|---|---|
| T10 | Gateway and service identity | 13, 15, 19, 30 |
| T11 | Event ordering and replay | 18, 21, 23 |
| T12 | Email, SMS and notification security | 09, 22, 32, 36 |

## E · Business rules and resilience

Families 17, 18, 36, 40

| ID | Category | Related families |
|---|---|---|
| T13 | Automated business functionality abuse | 10, 17, 36 |
| T14 | Payments, credits and subscriptions | 17, 18, 22, 40 |
| T15 | Business continuity and disaster recovery | 32, 36, 40 |

## F · Files, privacy and data protection

Families 27, 28, 29, 32, 33, 34, 35

| ID | Category | Related families |
|---|---|---|
| T16 | File sharing and collaboration | 14, 27, 28, 32 |
| T17 | Data lifecycle and consent | 17, 32, 39 |
| T18 | Database and storage authorization | 14, 15, 16, 32, 37 |
| T19 | Key and certificate lifecycle | 33, 34, 35 |

## G · Platform, delivery and AI

Families 37, 38, 39, 42

| ID | Category | Related families |
|---|---|---|
| T20 | Secure architecture and trust assumptions | 14, 15, 17, 37, 40 |
| T21 | Cloud and workload isolation | 15, 35, 37 |
| T22 | CI/CD and release permissions | 15, 33, 38, 39 |
| T23 | Incident response readiness | 32, 39, 40 |
| T24 | AI agent permissions and oversight | 15, 22, 39, 42 |
