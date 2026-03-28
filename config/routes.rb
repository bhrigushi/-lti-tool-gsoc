Rails.application.routes.draw do
  get  "/jwks.json",           to: "lti#jwks"
  post "/lti/oidc/login",      to: "lti#oidc_login"
  post "/lti/oidc/callback",   to: "lti#oidc_callback"
  get  "/health",              to: "lti#health"
end
