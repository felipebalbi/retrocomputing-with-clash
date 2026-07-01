module ControllingManyLeds where

import Clash.Annotations.TH
import Clash.Prelude

topEntity ::
        "SWITCHES" ::: Signal System (Vec 10 Bit) ->
        "LEDS" ::: Signal System (Vec 10 Bit)
topEntity = fmap reverse

-- Second version using bundle/unbundle
-- topEntity ::
--         "SWITCHES" ::: Signal System (Vec 2 Bit) ->
--         "LEDS" ::: Signal System (Vec 4 Bit)
-- topEntity switches =
--         fmap (map boolToBit) . bundle $
--                 both :> either :> onlyOne :> onlyTheSecond :> Nil
--     where
--         sw1 :> sw2 :> _ = unbundle $ map bitToBool <$> switches
--         both = sw1 .&&. sw2
--         either = sw1 .||. sw2
--         onlyOne = sw1 ./=. sw2
--         onlyTheSecond = (not <$> sw1) .&&. sw2

-- Exercise: Rewrite second version using ApplicativeDo extension
-- topEntity ::
--         "SWITCHES" ::: Signal System (Vec 2 Bit) ->
--         "LEDS" ::: Signal System (Vec 4 Bit)
-- topEntity switches = do
--         sw1 <- sig1
--         sw2 <- sig2
--         pure $
--                 map boolToBit $
--                         (sw1 && sw2)
--                                 :> (sw1 || sw2)
--                                 :> (sw1 /= sw2)
--                                 :> (not sw1 && sw2)
--                                 :> _
--     where
--         sig1 :> sig2 :> Nil = unbundle (map bitToBool <$> switches)

-- Exercise: Rewrite as f <$> switches
-- compute :: Vec 2 Bit -> Vec 4 Bit
-- compute switches = map boolToBit $ both :> either' :> onlyOne :> onlyTheSecond :> Nil
--     where
--         sw1 :> sw2 :> _ = map bitToBool switches
--         both = sw1 && sw2
--         either' = sw1 || sw2
--         onlyOne = sw1 /= sw2
--         onlyTheSecond = not sw1 && sw2
--
-- topEntity ::
--         "SWITCHES" ::: Signal System (Vec 2 Bit) ->
--         "LEDS" ::: Signal System (Vec 4 Bit)
-- topEntity switches = compute <$> switches

makeTopEntity 'topEntity
