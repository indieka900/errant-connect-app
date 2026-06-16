# ErrandConnect Mobile — API Endpoints Used

Base URL: configured in `lib/app/config/env.dart` (default `http://10.0.2.2:3000` Android emulator).

## Auth
| Method | Path | Mobile usage |
|--------|------|--------------|
| POST | `/auth/register` | Register |
| POST | `/auth/login` | Login |
| POST | `/auth/refresh` | Token refresh (interceptor) |
| POST | `/auth/logout` | Logout |
| GET | `/auth/me` | Session restore |
| POST | `/auth/password-reset/options` | Forgot password |
| POST | `/auth/password-reset/start` | Forgot password |
| POST | `/auth/password-reset/verify-otp` | Forgot password |
| POST | `/auth/reset-password` | Reset password |
| POST | `/auth/verify-email` | Email verification |
| PATCH | `/auth/change-password` | Settings |

## Users
| Method | Path | Mobile usage |
|--------|------|--------------|
| GET/PATCH | `/users/me` | Profile |
| PATCH | `/users/me/onboarding` | Onboarding |
| POST | `/users/me/enable-requester` | Dual role |
| POST | `/users/me/enable-helper` | Dual role |

## Tasks
| Method | Path | Mobile usage |
|--------|------|--------------|
| POST | `/tasks` | Create task |
| GET | `/tasks/browse` | Helper browse |
| GET | `/tasks/my-tasks` | My tasks |
| GET | `/tasks/:id` | Task detail |
| PATCH | `/tasks/:id` | Update status |
| PATCH | `/tasks/:id/postpone` | Postpone |
| DELETE | `/tasks/:id` | Cancel |
| POST | `/tasks/:id/proofs` | Submit proof |
| PATCH | `/tasks/:id/proofs/:proofId` | Approve/reject proof |

## Applications
| Method | Path | Mobile usage |
|--------|------|--------------|
| POST | `/applications/tasks/:taskId` | Apply |
| GET | `/applications/my` | My applications |
| POST | `/applications/:id/accept` | Accept helper |
| POST | `/applications/:id/reject` | Reject |
| DELETE | `/applications/:id` | Withdraw |

## Payments & Wallet
| Method | Path | Mobile usage |
|--------|------|--------------|
| POST | `/payments/initiate` | M-Pesa escrow |
| POST | `/payments/task/:taskId/query-mpesa` | Query status |
| GET | `/payments/me` | Payment history |
| GET | `/wallet` | Balance |
| GET | `/wallet/transactions` | Transactions |
| GET | `/wallet/withdrawals` | Withdrawals |
| POST | `/wallet/withdrawal-request` | Request withdraw |
| POST | `/wallet/top-up` | Top up |

## Subscriptions
| Method | Path | Mobile usage |
|--------|------|--------------|
| GET | `/subscriptions/plans` | Plans |
| GET | `/subscriptions/me` | My subscription |
| POST | `/subscriptions/checkout` | Checkout |

## Chat & Notifications
| Method | Path | Mobile usage |
|--------|------|--------------|
| POST | `/chat/room` | Get/create room |
| GET | `/chat/rooms` | Room list |
| GET | `/chat/room/:roomId/messages` | Messages |
| POST | `/chat/message` | Send message |
| GET | `/notifications` | Inbox |

## Reviews, Disputes, Reports
| Method | Path | Mobile usage |
|--------|------|--------------|
| POST | `/reviews` | Submit review |
| GET | `/reviews/me/given` | My reviews |
| POST | `/disputes` | Open dispute |
| POST | `/reports` | Report (TODO UI) |

## Helper profiles & Analytics
| Method | Path | Mobile usage |
|--------|------|--------------|
| GET/PATCH | `/helper-profiles/me` | Helper profile |
| GET/POST/DELETE | `/helper-profiles/me/service-locations` | Service areas |
| GET | `/helper-analytics/overview` | Helper dashboard |
| GET | `/requester-analytics/overview` | Requester dashboard |

## Algorithms
| Method | Path | Mobile usage |
|--------|------|--------------|
| GET | `/algorithms/tasks/:taskId/helper-matches` | Match % |
| POST | `/algorithms/tasks/price-suggestion` | Price hint |
| GET | `/algorithms/users/:userId/trust-score` | Trust score |
| GET | `/algorithms/admin/risk-flags` | Admin risk |

## Admin (ADMIN role)
All `/admin/*` endpoints — see Backend `admin.controller.ts`.

## Upload
| Method | Path | Mobile usage |
|--------|------|--------------|
| POST | `/upload` | Multipart uploads |

## Socket.IO events
`chat:join`, `chat:send`, `chat:typing`, `chat:read`, `notification:new`