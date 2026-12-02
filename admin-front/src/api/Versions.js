import Request from "@/js/Request";

export default {
	save(params) {
		return Request[params.id ? 'put' : 'post'](`/versions`, params)
	},
	load(id) {
		return Request.get(`/versions/${id}`)
	},
	list() {
		return Request.get("/versions")
	},
	delete(id) {
		return Request.delete(`/versions/${id}`)
	}
}