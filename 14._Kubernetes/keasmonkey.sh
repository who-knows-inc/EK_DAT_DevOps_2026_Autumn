#!/bin/bash
while true
do
    echo "Choosing a pod to kill..."
    PODS=$(kubectl get pods --no-headers --field-selector=status.phase=Running -o custom-columns=NAME:.metadata.name)
    POD_COUNT=$(echo "$PODS" | grep -c .)
    if [ "$POD_COUNT" -eq 0 ]; then
        echo "No pods found. Exiting loop."
        break
    fi
    K=$(( (RANDOM % POD_COUNT) + 1))
    TARGET_POD=$(echo "$PODS" | sed -n "${K}p")
    echo "Killing pod $TARGET_POD"
    kubectl delete pod "$TARGET_POD" --wait=false
    sleep 1
done
