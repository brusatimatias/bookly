module LegalHelper
  # Who runs Bookly and where to reach them, for the legal texts.
  def legal_details
    { operator: Rails.configuration.x.operator_name, email: Rails.configuration.x.contact_email }
  end
end
