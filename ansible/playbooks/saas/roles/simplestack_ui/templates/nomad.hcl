job "{{ domain }}" {
  region = "{{ fact_instance.region }}"
  datacenters = ["{{ fact_instance.datacenter }}"]
  type = "service"

{% if software.constraints is defined and software.constraints.location is defined %}
  constraint {
    attribute    = "${meta.location}"
    set_contains = "{{ software.constraints.location }}"
  }
{% endif %}

{% if software.constraints is defined and software.constraints.instance is defined %}
  constraint {
    attribute    = "${meta.instance}"
    set_contains = "{{ software.constraints.instance }}"
  }
{% endif %}

  group "{{ domain }}" {
    count = {{ software.scale | default(1) }}

    network {
      port "http" {
        to = 3000
      }
    }

    service {
      name = "{{ service_name }}"
      port = "http"
      provider = "nomad"
      tags = [
        {{ lookup('template', '../../traefik/templates/traefik_tag.j2') | indent(8) }}
      ]
    }

    task "{{ domain }}-http" {
      driver = "docker"

      env {
        NODE_ENV = "production"
        PORT = "3000"
        HOSTNAME = "0.0.0.0"
        NEXTAUTH_URL = "https://{{ domain }}"
        NEXTAUTH_SECRET = "{{ lookup('simple-stack-ui', type='secret', key=domain, subkey='NEXTAUTH_SECRET', missing='error') }}"
        AUTH_SECRET = "{{ lookup('simple-stack-ui', type='secret', key=domain, subkey='NEXTAUTH_SECRET', missing='error') }}"
        AUTH_TRUST_HOST = "true"
        DATABASE_URL = "/app/data/simple-stack.db"
      }

      user = "nextjs"

      config {
        image = "ghcr.io/wiseflat/simple-stack-ui-next:{{ catalogs.simplestack_ui.version }}"
        ports = ["http"]
        volumes =  [
          "{{ software_path }}/app/data:/app/data:rw"
        ]
      }

      resources {
        cpu    = {{ size[software.size].cpu }}
        memory = {{ size[software.size].memory }}
      }
    }
  }
}
