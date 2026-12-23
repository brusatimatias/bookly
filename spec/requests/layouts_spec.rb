require "rails_helper"

RSpec.describe "Layouts", type: :request do
  let(:business) { create(:business, name: "Barbería Centro") }

  it "serves its font itself, without calling third parties" do
    get root_path

    head = Nokogiri::HTML(response.body).at_css("head")
    expect(head.at_css("link[rel=preload][as=font]")["href"]).to match(%r{\A/assets/inter-latin-\w+\.woff2\z})
    expect(head.css("link").map { |link| link["href"] }).to all(start_with("/"))
  end

  describe "public layout" do
    it "has the header with sign in link and the footer" do
      get root_path

      expect(response.body).to include("Iniciar sesión", "Reservas de turnos online")
    end

    it "credits Bookly on business pages, without sign in link" do
      use_business_host(business)
      get business_path

      expect(response.body).to include("Reservas online con Bookly")
      expect(response.body).not_to include(new_session_path)
    end

    it "links to the legal pages and Bookly's contact in the footer" do
      get root_path

      expect(footer.css("a").map { |link| link["href"] }).to eq([
        "http://example.com/privacy", "http://example.com/terms", "mailto:#{Rails.configuration.x.contact_email}"
      ])
    end

    it "shows the business's contact and the legal pages, on the app's domain, in a business's footer" do
      business.update!(address: "Av. Siempreviva 742", contact_phone: "11 5555-0000", contact_email: "hola@centro.example")
      use_business_host(business)
      get business_path

      expect(footer.text).to include("Barbería Centro", "Av. Siempreviva 742")
      expect(footer.css("a").map { |link| link["href"] }).to eq(%w[
        tel:1155550000 mailto:hola@centro.example http://example.com/ http://example.com/privacy http://example.com/terms
      ])
    end

    it "leaves a suspended business's details out of the footer" do
      business.update!(address: "Av. Siempreviva 742")
      business.suspend!
      use_business_host(business)
      get business_path

      expect(footer.text).to include("Privacidad")
      expect(footer.text).not_to include("Barbería Centro", "Av. Siempreviva 742")
    end

    def footer
      Nokogiri::HTML(response.body).at_css("footer")
    end
  end

  describe "auth layout" do
    it "wraps the sign in form in a card with the language switcher" do
      get new_session_path

      expect(response.body).to include('class="card', "English")
      expect(response.body).not_to include("<footer")
      expect(response.body).to include("http://example.com/privacy", "http://example.com/terms")
    end
  end

  describe "admin layout" do
    def sign_in_with_role(role)
      user = create(:user, name: "Lucía Fernández")
      create(:membership, business: business, user: user, role: role)
      sign_in_as(user)
    end

    it "shows the business, the role, the user and the navigation" do
      sign_in_with_role(:owner)

      get admin_root_path(business)

      expect(response.body).to include("Barbería Centro", "Dueño", "Lucía Fernández", "LF", "Inicio", "Servicios", "Profesionales", "Bloqueos", "Disponibilidad", "Equipo", "Configuración", "Página pública")
      expect(response.body).to include('data-controller="sidebar"')
      expect(response.body).to include(%(href="http://#{business.slug}.example.com/"))
    end

    it "highlights the current section" do
      sign_in_with_role(:owner)

      get admin_team_path(business)

      expect(response.body).to match(/<a[^>]*aria-current="page"[^>]*href="#{admin_team_path(business)}"|<a[^>]*href="#{admin_team_path(business)}"[^>]*aria-current="page"/)
    end

    it "keeps professionals highlighted while editing a professional's hours" do
      sign_in_with_role(:owner)
      professional = with_business(business) { create(:professional) }

      get edit_admin_professional_schedule_path(business, professional)

      expect(response.body).to match(/<a[^>]*aria-current="page"[^>]*href="#{admin_professionals_path(business)}"|<a[^>]*href="#{admin_professionals_path(business)}"[^>]*aria-current="page"/)
    end

    it "keeps settings highlighted on the booking rules tab" do
      sign_in_with_role(:owner)

      get edit_admin_settings_path(business)

      expect(response.body).to match(/<a[^>]*aria-current="page"[^>]*href="#{edit_admin_business_path(business)}"|<a[^>]*href="#{edit_admin_business_path(business)}"[^>]*aria-current="page"/)
    end

    it "hides the team section from professionals, but not services, professionals and blocks" do
      sign_in_with_role(:professional)

      get admin_root_path(business)

      expect(response.body).not_to include(admin_team_path(business), edit_admin_business_path(business))
      expect(response.body).to include(admin_services_path(business), admin_professionals_path(business), admin_time_blocks_path(business))
    end
  end
end
