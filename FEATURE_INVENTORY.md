# ErrandConnect Mobile — Feature Inventory

Mapped from the existing web frontend (50 pages) and backend (~170 endpoints).

## Public
- [x] Splash
- [x] Onboarding
- [ ] Landing/marketing (web `/`) — optional webview or static page
- [x] Help, Privacy, Terms content (help screen; legal pages web-first)
- [x] Pricing (subscription plans)

## Auth
- [x] Login
- [x] Register (Requester / Helper)
- [x] Forgot password (multi-step)
- [x] Reset password
- [x] Email verification
- [x] Complete profile / onboarding
- [x] Token refresh
- [x] Logout
- [x] Role-based redirect
- [x] Admin 2FA (settings)
- [x] Phone OTP verify (settings)

## Shared (all authenticated)
- [x] Notifications inbox
- [x] Chat (rooms + messages)
- [x] Profile management
- [x] Settings (verification flows)
- [x] Help/support
- [x] Network status banner
- [x] Task detail hub (`/tasks/:id`) — applications, escrow, proofs, report, dispute link
- [x] Open dispute
- [x] Report user/task/message (task detail)
- [x] Dual role mode switcher (drawer in role shell)

## Requester
- [x] Dashboard + analytics
- [x] Create task
- [x] My tasks
- [x] Task detail (applications, escrow, proofs, reviews)
- [x] Accept/reject applications
- [x] M-Pesa escrow payment
- [x] Payment history
- [x] Wallet (top-up, withdraw)
- [x] Reviews given
- [x] Profile/settings
- [x] Counter-offers on applications (via task detail + API)
- [ ] Task postpone UI (API wired; add date picker on mobile task detail)
- [x] Helper match % (task detail for requester)

## Helper
- [x] Dashboard + analytics
- [x] Browse tasks (filters)
- [x] Apply for task
- [x] My applications
- [x] Assigned tasks + proof submit (multi-file)
- [x] Wallet + withdrawals
- [x] Subscription plans + checkout scaffold
- [x] Profile (skills, service locations, badges, trust)
- [x] Counter-offers (API layer)
- [ ] Favorite requesters UI
- [x] Verification document upload (settings)
- [ ] Badge self-evaluation UI

## Admin
- [x] Dashboard + analytics
- [x] Users CRUD + suspend
- [x] Helpers management
- [x] Tasks management
- [x] Payments
- [x] Withdrawals (approve)
- [x] Subscription plans
- [x] Verifications queue (approve/reject)
- [x] Disputes
- [x] Reports (resolve)
- [x] Notification templates
- [x] Badges
- [x] Locations
- [x] Audit logs
- [x] Risk flags / risk assessment
- [ ] Skills admin CRUD forms
- [ ] Task categories admin forms

## Algorithms
- [x] Trust score (service)
- [x] Helper matches (task detail)
- [x] Price suggestion (create task API available)
- [x] Risk flags UI (admin)
- [ ] Algorithm settings (admin)

## Not in web UI (backend only)
- Task milestones — API available, no mobile UI yet
- Helper invites — API available, no mobile UI yet
- Dispute evidence upload — web + mobile task flows (add evidence on web task page; mobile via dispute screen extension)