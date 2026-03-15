#!/bin/bash

Observacao1() {
   local vel_ssd=$(sudo hdparm -t /dev/sdb1 | grep 'MB/sec' | awk '{print $11}')
   echo "$vel_ssd"
}

Observacao2() {
    local vel_hdd=$(sudo hdparm -t /dev/sda1 | grep 'MB/sec' | awk '{print $11}')
    echo "$vel_hdd"
}

Analise1() {
    local vel_ssd=$1
    local vel_hdd=$2
    local resposta1="I"
    if (( $(echo "$vel_ssd > $vel_hdd" | bc -l) )); then
        resposta1="S"
    elif (( $(echo "$vel_ssd < $vel_hdd" | bc -l) )); then
        resposta1="H"
    fi
    echo "$resposta1"
}
                              
Analise2() {                                     
    local prioridade_hdd=$(swapon --show=NAME,PRIO --noheadings | grep "/dev/sda1" | awk '{print $2}')
    local prioridade_ssd=$(swapon --show=NAME,PRIO --noheadings | grep "/dev/sdb1" | awk '{print $2}')
    local resposta2="I"                                                                                                                                                               
    if (( $(echo "$prioridade_hdd > $prioridade_ssd" | bc -l ) )); then
        resposta2="H"                                                      
    elif (( $(echo "prioridade_hdd < $prioridade_ssd" | bc -l) )); then
        resposta2="S"                                 
    fi
    echo "$resposta2"
}
                                                                                    
Analise3() {
    local resposta1=$1
    local resposta2=$2

    if [ "$resposta1" = "$resposta2" ]; then
        echo ""
    else       
        echo "$resposta1"
    fi
}

Execucao() {
    local afazer=$1
    if [ "$afazer" = "I" ]; then
        sudo swapoff /dev/sda1 && sudo swapon --priority 5 /dev/sda1
        sudo swapoff /dev/sdb1 && sudo swapon --priority 5 /dev/sdb1
    elif [ "$afazer" = "S" ]; then
        sudo swapoff /dev/sdb1 && sudo swapon --priority 6 /dev/sdb1
        sudo swapoff /dev/sda1 && sudo swapon --priority 4 /dev/sda1
    else
        sudo swapoff /dev/sdb1 && sudo swapon --priority 4 /dev/sdb1
        sudo swapoff /dev/sda1 && sudo swapon --priority 6 /dev/sda1
    fi                        
}                                                                     

Mestre() {
    while true; do
        local vel_ssd=$(Observacao1)
        local vel_hdd=$(Observacao2)
                                
        local resposta1=$(Analise1 "$vel_ssd" "$vel_hdd")

        #tirando variaveis
        unset vel_ssd
        unset vel_hdd
        
        local resposta2=$(Analise2) # exemplo: prioridades atuais

        local resultado=$(Analise3 "$resposta1" "$resposta2")
                                         
        unset resposta1
        unset resposta2
                                                                                                                  
        if [ -n "$resultado" ]; then           
            Execucao "$resultado"
        fi
        unset resultado
        sleep 60
    done
 }
# Executa o mestre
Mestre
                      
