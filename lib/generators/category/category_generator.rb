# frozen_string_literal: true

require "rails/generators/named_base"

class CategoryGenerator < Rails::Generators::NamedBase
  source_root File.expand_path("templates", __dir__)

    class_option :skip_views, type: :boolean, default: false, desc: "Skip generating views"
    class_option :skip_model, type: :boolean, default: false, desc: "Skip generating model and migration"

    def normalize_names
      @singular_name = file_name.singularize
      @plural_name   = file_name.pluralize
      @class_name    = @singular_name.camelize
      @table_name    = @plural_name
    end

    def create_model_and_migration
      return if options[:skip_model]

      # Model
      template "model.rb.tt", File.join("app/models", "#{@singular_name}.rb")

      # Migration file name with timestamp
      timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
      migration_name = "create_#{@table_name}"
      migration_file = File.join("db/migrate", "#{timestamp}_#{migration_name}.rb")
      template "migration.rb.tt", migration_file
    end

    def create_controller
      template "controller.rb.tt", File.join("app/controllers", "#{@plural_name}_controller.rb")
    end

    def create_views
      return if options[:skip_views]

      views_dir = File.join("app/views", @plural_name)
      empty_directory views_dir
      template File.join("views", "_form.html.erb.tt"), File.join(views_dir, "_form.html.erb")
      template File.join("views", "index.html.erb.tt"), File.join(views_dir, "index.html.erb")
      template File.join("views", "show.html.erb.tt"), File.join(views_dir, "show.html.erb")
      template File.join("views", "new.html.erb.tt"), File.join(views_dir, "new.html.erb")
      template File.join("views", "edit.html.erb.tt"), File.join(views_dir, "edit.html.erb")
    end

    def insert_routes
      routes_path = File.join("config", "routes.rb")
      unless File.exist?(routes_path)
        say_status :error, "Could not find config/routes.rb", :red
        return
      end

      route_line = "  resources :#{@plural_name}\n"

      routes_content = File.read(routes_path)
      if routes_content.include?("resources :#{@plural_name}")
        say_status :identical, "route resources :#{@plural_name}", :blue
        return
      end

      insert_after = /devise_for\s+:users.*\n/i
      if routes_content.match?(insert_after)
        inject_into_file routes_path, route_line, after: routes_content.match(insert_after).to_s
      else
        # fallback: insert before root if available
        if routes_content.include?("root ")
          inject_into_file routes_path, route_line, before: /\s*root\s+"/i
        else
          # fallback: append before end
          inject_into_file routes_path, route_line, before: /end\s*\z/
        end
      end
    end

    def add_user_association
      user_model_path = File.join("app", "models", "user.rb")
      unless File.exist?(user_model_path)
        say_status :error, "Could not find app/models/user.rb", :red
        return
      end

      association_line = "  has_many :#{@plural_name}, dependent: :destroy\n"
      content = File.read(user_model_path)
      if content.include?(association_line.strip)
        say_status :identical, "User association has_many :#{@plural_name}", :blue
        return
      end

      inject_into_class user_model_path, "User", association_line
    end

    def finishing_message
      say "\nCategory '#{@class_name}' generated. Next steps:", :green
      unless options[:skip_model]
        say "  - Run rails db:migrate to create the #{@table_name} table", :green
      end
      say "  - Visit /#{@plural_name} to access the new section", :green
    end
  end
