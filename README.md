# LTI 1.3 Tool Provider — CircuitVerse GSoC 2026 POC

Built by Bhrigushi Sharma for CircuitVerse GSoC 2026
GitHub: github.com/Bhrigushi

## What is this?
A minimal LTI 1.3 Tool Provider built in Ruby on Rails demonstrating 
the OIDC launch flow for CircuitVerse's Assignment Suite project.

## Endpoints
- GET /health — Health check
- GET /jwks.json — Public key endpoint
- POST /lti/oidc/login — OIDC login initiation
- POST /lti/oidc/callback — Launch callback, validates JWT and displays claims

## Gems Used
- jwt — JWT encoding/decoding
- json-jwt — JSON Web Key handling
- rack-cors — Cross origin requests

## How to Run
1. Clone this repo
2. Run bundle install
3. Run rails server
4. Visit http://localhost:3000/health

## What each endpoint does
- JWKS: Serves the tool's public RSA key for JWT verification
- OIDC Login: Generates state and nonce, redirects to platform
- OIDC Callback: Validates JWT from platform, displays decoded claims
* ...
