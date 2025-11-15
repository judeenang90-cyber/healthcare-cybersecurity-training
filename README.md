Healthcare Cybersecurity Training Smart Contract

This project implements a Clarity smart contract that models a healthcare-focused security awareness and certification platform. It is designed for providers who run phishing simulations, compliance training, and incident reporting across clinical and administrative staff.

Key capabilities:
- Register healthcare staff as trainees and track which modules they complete.
- Record completion of training modules such as phishing-awareness, HIPAA-compliance, or secure-email-use.
- Allow trainees to submit incident reports with severity levels for suspicious emails or security events.
- Let an admin update incident status as it moves from open to triaged or resolved.
- Issue and revoke training certifications on-chain so that completion history is auditable.

Under the hood the contract uses Clarity data maps to store trainees, module completions, incidents, and certifications, while enforcing admin-only operations with explicit access checks.
