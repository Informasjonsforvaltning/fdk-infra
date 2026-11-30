locals {
  # Health and metrics endpoints are for the cluster only.
  cloud_armor_internal_paths = "request.path.urlDecode().lower().matches('^/+(?:ping|ready|prometheus|actuator|metrics)|/(?:ping|ready|prometheus|actuator|metrics)(?:[/;.]|$)')"

  # Forum paths carry user-chosen slugs that can contain these words.
  cloud_armor_internal_path_prefixes = "request.path.urlDecode().lower().matches('^/+(?:ping|ready|prometheus|actuator|metrics)|/[.][.]?(?:/|$)|;')"

  # Per-host request limits, counted per client IP. A limit of N requests per
  # second is written as count N×10 per 10 s, and N per minute as count N per 60 s.
  cloud_armor_throttles = {
    admin = {
      "catalog-admin-service.fellesdatakatalog.digdir.no" = { priority = 1400, count = 60, interval_sec = 10 }
      "catalog-history.fellesdatakatalog.digdir.no"       = { priority = 1401, count = 10, interval_sec = 10 }
    }
    # The admin GUI requests the status of every datasource at once when its
    # list loads, so harvest-admin.api gets a higher limit than the other hosts.
    harvesters = {
      "harvest-admin.api.fellesdatakatalog.digdir.no" = { priority = 1400, count = 500, interval_sec = 10 }
    }
    registration = {
      "begrepskatalog.fellesdatakatalog.digdir.no" = { priority = 1400, count = 500, interval_sec = 10 }
      "catalog.api.fellesdatakatalog.digdir.no"    = { priority = 1401, count = 100, interval_sec = 10 }
    }
    search = {
      "search.api.fellesdatakatalog.digdir.no" = { priority = 1400, count = 100, interval_sec = 10 }
    }
    services = {
      "aisearch.api.fellesdatakatalog.digdir.no"             = { priority = 1400, count = 10, interval_sec = 60 }
      "data-service-catalog.api.fellesdatakatalog.digdir.no" = { priority = 1401, count = 100, interval_sec = 10 }
      "resource.api.fellesdatakatalog.digdir.no"             = { priority = 1402, count = 50, interval_sec = 10 }
      "statistics.api.fellesdatakatalog.digdir.no"           = { priority = 1403, count = 40, interval_sec = 10 }
    }
  }
}
