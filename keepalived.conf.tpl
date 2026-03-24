vrrp_instance VI_1 {
    state ${VRRP_ROLE}
    interface ${VRRP_INTERFACE}
    virtual_router_id ${VRRP_ROUTER_ID}
    priority ${VRRP_PRIORITY}
    advert_int 1

    virtual_ipaddress {
        ${VRRP_VIRTUAL_IP} dev ${VRRP_INTERFACE}
    }
}

