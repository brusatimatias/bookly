module LegalHelper
  # Who runs Bookly and where to reach them, for the legal texts.
  def legal_details
    { operator: Rails.configuration.x.operator_name, email: Rails.configuration.x.contact_email }
  end

  # "By ... you accept the terms of service and the privacy policy", under a
  # form's submit button. The links open in a new tab, to keep what was typed.
  def legal_notice(action)
    links = { terms: terms_url(subdomain: false), privacy: privacy_url(subdomain: false) }.to_h do |page, url|
      [ page, link_to(t("legal.notice.#{page}"), url, target: "_blank", class: "link") ]
    end

    tag.p(t("legal.notice.#{action}_html", **links), class: "text-xs text-gray-500")
  end
end
