import { application } from "application"
import SchoolsMapController from "controllers/schools_map_controller"

alert("Controllers index.js loaded!")

alert("About to register schools-map controller")
console.log("Registering schools-map controller")
console.log("SchoolsMapController:", SchoolsMapController)
application.register("schools-map", SchoolsMapController)
console.log("Schools-map controller registered")
alert("Schools-map controller registered!")

