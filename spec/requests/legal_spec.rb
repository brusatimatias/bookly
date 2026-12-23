require "rails_helper"

RSpec.describe "Legal pages", type: :request do
  around do |example|
    config = Rails.configuration.x
    original = [ config.operator_name, config.contact_email ]
    config.operator_name = "Ana Operadora"
    config.contact_email = "legal@bookly.example"
    example.run
  ensure
    config.operator_name, config.contact_email = original
  end

  { "privacy" => "Política de privacidad", "terms" => "Términos del servicio" }.each do |page, title|
    describe "GET /#{page}" do
      it "shows the text to anyone, with who runs Bookly and how to reach them" do
        get "/#{page}"

        expect(response).to have_http_status(:ok)
        expect(response.body).to include(title, "Ana Operadora", "mailto:legal@bookly.example")
        expect(response.body).not_to include("%{")
      end

      it "is available in English" do
        get "/#{page}", headers: { "Accept-Language" => "en" }

        expect(response.body).to include('lang="en"', I18n.t("legal.#{page}.title", locale: :en))
      end

      it "can't be taken as a business's address" do
        expect(build(:business, slug: page)).not_to be_valid
      end

      # The i18n spec compares keys, not the lists under them.
      it "has the same paragraphs and list items in both languages" do
        shape = lambda do |locale|
          I18n.t("legal.#{page}.sections", locale: locale).transform_values do |section|
            [ section[:body].size, section[:items]&.size ]
          end
        end

        expect(shape.call(:es)).to eq(shape.call(:en))
      end
    end
  end
end
