# Pin npm packages by running ./bin/importmap

pin "application", preload: true
pin "@hotwired/stimulus", to: "@hotwired--stimulus.js" # @3.2.2
pin "leaflet.markercluster", to: "leaflet.markercluster.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "trix"
pin "@rails/actiontext", to: "actiontext.esm.js"

# DataTables dependencies
pin "jquery", to: "https://code.jquery.com/jquery-3.7.1.min.js"
pin "datatables.net", to: "https://cdn.datatables.net/2.3.4/js/dataTables.js"
