#!/bin/sh
# export_all.sh
#

for p in back_plate front_body carrier disc_retainer pinion shaft knob; do
    openscad -o "stl/${p}.stl" -D "part=\"${p}\"" rackwork_slide.scad &
done
wait

