class JwtToken
  ALGORITHM = "HS256".freeze

  class << self
    def encode(user)
      JWT.encode({ sub: user.id, iat: Time.current.to_i }, secret, ALGORITHM)
    end

    def decode(token)
      JWT.decode(token, secret, true, { algorithm: ALGORITHM }).first
    end

    private

    def secret
      ENV.fetch("JWT_SECRET") { Rails.application.secret_key_base }
    end
  end
end
