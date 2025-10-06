import { application } from "application"
import SchoolsFilterController from "controllers/schools_filter_controller"

console.log("Registering schools-filter controller")
application.register("schools-filter", SchoolsFilterController)
console.log("Schools-filter controller registered")

