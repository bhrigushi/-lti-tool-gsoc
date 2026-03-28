class LtiController < ApplicationController
  skip_before_action :verify_authenticity_token

  # GET /jwks.json
  def jwks
    render json: { keys: [jwt_keypair[:public_jwk]] }
  end

  # POST /lti/oidc/login
  def oidc_login
    state = SecureRandom.hex(16)
    nonce = SecureRandom.hex(16)

    session[:lti_state] = state
    session[:lti_nonce] = nonce

    redirect_to build_auth_url(state, nonce), allow_other_host: true
  end

  # POST /lti/oidc/callback
  def oidc_callback
    id_token = params[:id_token]
    state    = params[:state]

    unless state == session[:lti_state]
      render plain: "Invalid state", status: :unauthorized
      return
    end

    claims = decode_jwt(id_token)

    if claims
      render html: launch_success_html(claims).html_safe
    else
      render plain: "Invalid JWT", status: :unauthorized
    end
  end

  def health
    render json: { status: "ok" }
  end

  private

    def jwt_keypair
      @jwt_keypair ||= begin
        private_key = OpenSSL::PKey::RSA.generate(2048)
        public_key  = private_key.public_key
        jwk = {
          kty: "RSA",
          kid: "lti-tool-key-1",
          use: "sig",
          alg: "RS256",
          n: Base64.urlsafe_encode64(public_key.n.to_s(2), padding: false),
          e: Base64.urlsafe_encode64(public_key.e.to_s(2), padding: false)
        }
        { private_key: private_key, public_jwk: jwk }
      end
    end

    def build_auth_url(state, nonce)
      base = params[:oidc_auth_url] ||
             "https://saltire.lti.app/platform/auth"
      uri  = URI.parse(base)
      uri.query = URI.encode_www_form(
        response_type: "id_token",
        response_mode: "form_post",
        scope:         "openid",
        client_id:     params[:client_id] || "lti-tool",
        redirect_uri:  callback_url,
        login_hint:    params[:login_hint],
        lti_message_hint: params[:lti_message_hint],
        state:         state,
        nonce:         nonce
      )
      uri.to_s
    end

    def callback_url
      "#{request.base_url}/lti/oidc/callback"
    end

    def decode_jwt(token)
      header = JSON.parse(
        Base64.urlsafe_decode64(token.split(".").first + "==")
      )
      JWT.decode(token, nil, false).first
    rescue StandardError
      nil
    end

    def launch_success_html(claims)
      rows = claims.map do |k, v|
        "<tr><td><b>#{k}</b></td><td>#{v}</td></tr>"
      end.join
      <<~HTML
        <html>
        <head><title>LTI Launch Success</title>
        <style>
          body { font-family: Arial; padding: 20px; background: #f0f8ff; }
          h1 { color: #2e7d32; }
          table { border-collapse: collapse; width: 100%; }
          td { border: 1px solid #ccc; padding: 8px; }
          tr:nth-child(even) { background: #e8f5e9; }
        </style>
        </head>
        <body>
          <h1>✅ LTI 1.3 Launch Successful!</h1>
          <h3>Decoded JWT Claims:</h3>
          <table>#{rows}</table>
          <br>
          <p><i>Built by Bhrigushi Sharma for CircuitVerse GSoC 2026</i></p>
        </body>
        </html>
      HTML
    end
end