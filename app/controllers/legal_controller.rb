# The privacy policy and the terms of service. Their text lives in
# config/locales/*/views/legal.yml: keep it true to what the app does, and
# change UPDATED_ON along with it.
class LegalController < ApplicationController
  UPDATED_ON = Date.new(2026, 12, 23)

  allow_unauthenticated_access

  def privacy
  end

  def terms
  end
end
