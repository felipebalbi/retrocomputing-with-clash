module ControllingManyLeds where

import Clash.Annotations.TH
import Clash.Prelude

topEntity ::
        "SWITCHES" ::: Signal System (Vec 10 Bit) ->
        "LEDS" ::: Signal System (Vec 10 Bit)
topEntity = fmap reverse

makeTopEntity 'topEntity
