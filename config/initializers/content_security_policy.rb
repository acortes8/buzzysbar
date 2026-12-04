# Be sure to restart your server when you modify this file.

# Tells browsers what pages may load, so that if a bug ever let someone inject
# a <script> into a page, the browser would refuse to run it. Scripts only come
# from our own domain (importmap serves vendored packages like Leaflet from
# here too); the one inline script, the importmap itself, carries a nonce.
# test/system/content_security_policy_test.rb checks the main pages load
# nothing it blocks. See
# https://guides.rubyonrails.org/security.html#content-security-policy-header
Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.script_src  :self
    # Inline styles are allowed: Turbo's progress bar, Trix and the stats chart
    # use them, and styles can't run code.
    policy.style_src   :self, :unsafe_inline, "https://fonts.googleapis.com"
    policy.font_src    :self, "https://fonts.gstatic.com"
    # Map tiles come from OpenStreetMap. Trix previews attachments as data: and
    # blob: URLs.
    policy.img_src     :self, :data, :blob, "https://tile.openstreetmap.org"
    policy.connect_src :self
    policy.object_src  :none
    policy.base_uri    :self
    policy.form_action :self
    policy.frame_ancestors :self
  end

  # A fresh nonce for each response, for the importmap's inline script.
  config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[ script-src ]
end
