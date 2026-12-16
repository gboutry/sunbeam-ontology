import ael.ref
import ext

ext.Capability("identity") {
    title = "Identity integration"
    statement = "Sunbeam integrates Keystone so operators can authenticate and select a project."
    acceptance = "Request a scoped token and check the returned project."
}

ext.Service("keystone") {
    title = "Keystone service"
    statement = "Keystone provides the identity API for the selected cloud."
    parent = ref.component("services")
    satisfies = [ref.requirement("identity")]
}

ext.Capability("images") {
    title = "Image integration"
    statement = "Sunbeam integrates Glance so authorized projects can retrieve images for compute workloads."
    acceptance = "Retrieve the requested image using the selected project credentials."
    depends_on = [ref.requirement("identity")]
}

ext.Service("glance") {
    title = "Glance service"
    statement = "Glance provides the image API for the selected cloud."
    parent = ref.component("services")
    satisfies = [ref.requirement("images")]
}

ext.Option("boot_image") {
    title = "Boot from image"
    statement = "Validate the selected boot path separately from compute and its required services."
    option_for = ref.requirement("compute")
    depends_on = [ref.requirement("images")]
}

ext.Option("boot_volume") {
    title = "Boot from existing volume"
    statement = "Validate the selected boot path separately from compute and its required services."
    option_for = ref.requirement("compute")
    depends_on = [ref.requirement("block_storage")]
}
