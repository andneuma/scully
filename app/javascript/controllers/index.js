import { application } from "application"
import SchoolsFilterController from "controllers/schools_filter_controller"
import SchoolsMapController from "controllers/schools_map_controller"

console.log("Registering schools-filter controller")
application.register("schools-filter", SchoolsFilterController)
console.log("Schools-filter controller registered")

console.log("Registering schools-map controller")
application.register("schools-map", SchoolsMapController)
console.log("Schools-map controller registered")

