const app = Vue.createApp({
    data() {
        return {
            open: false,
            ownedvehs:[],
            currentShop:[],
            selectedveh:{},
            userdata: {}
        }
    },
    computed: {

    },
    methods: {
        key(e){if(e.key==='Escape'){this.closepanel()}},
        closepanel(){
            fetch(`https://${GetParentResourceName()}/close`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({})
            })
            .then(r => {
                if (r.ok){
                    this.openpanel(!this.open)
                    this.selectedveh = {}
                }
            })
        },
        openpanel(s){
            const main = document.querySelector('.vehpanel')
            if(s){
                this.open = true
                main.style = 'animation: megnyit 0.3s ease-in;'
                setTimeout(()=>{
                    main.style = 'opacity: 1;'
                }, 290)
            } else{
                main.style = 'animation: becsuk 0.3s ease-in;'
                setTimeout(()=>{
                    this.open = false
                    main.style = 'opacity: 0;'
                }, 290)
            }
        },
        refresh(){
            fetch(`https://${GetParentResourceName()}/refresh`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({})
            })
            .then(r => r.json())
            .then(d => {
                this.ownedvehs = d.veh
                this.currentShop = d.s
                this.selectedveh = {}
            })
        },
        Sellveh(){
            fetch(`https://${GetParentResourceName()}/sellveh`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(this.selectedveh)
            })
            .then(r => {
                if (r.ok){
                    this.refresh()
                }
            })
        },
        Remove(i){
            fetch(`https://${GetParentResourceName()}/remove`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(i)
            })
            .then(r => {
                if (r.ok){
                    this.refresh()
                }
            })
        },
        TesztVeh(i){
            fetch(`https://${GetParentResourceName()}/tesztveh`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(i)
            })
            .then(r => {
                if (r.ok){
                    this.closepanel()
                }
            })
        },
        Buy(i){
            fetch(`https://${GetParentResourceName()}/buycar`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(i)
            })
            .then(r => {
                if (r.ok){
                    this.closepanel()
                }
            })
        }
    },
    mounted() {
        window.addEventListener('message', (e) => {
            const item = e.data

            switch(item.type){
                case 'open':
                    this.openpanel(!this.open)
                    this.ownedvehs = item.veh
                    this.currentShop = item.s
                    this.userdata = item.user
                    break
                default:
                    break
            }
        })

        window.addEventListener('keydown', this.key)
    },
})
app.mount('#app');