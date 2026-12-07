# Fibo Inspector - MT4 Design Specification

## Purpose
A standalone MT4/MQL4 chart observer for the compiled DARIC FIBO indicator (.ex4). It does not need the indicator source code. It reads chart objects exposed by MT4, records their properties, and does not place, modify, or close trades or modify the indicator.

The same Inspector implementation and output schema must support:
- a normal live/demo chart; and
- the MT4 Strategy Tester Visual Mode chart, provided DARIC FIBO is actually loaded and creates chart objects in that tester context.

Do not create a separate tester-only logger or duplicate implementation.

## Confirmed chart objects from supplied screenshots
- Fibonacci object: name `XIT_FIBO`, MT4 object type shown as Fibo.
- Buy arrow object: name `UpArrow`, blue, Arrow code shown as 241 in the supplied example.
- Sell arrow object: name `DownArrow`, red, Arrow code shown as 242 in the supplied example.
- The indicator has separate inputs `Fibo Trigger Percent = 0.382` and `Fibo Take Profit Percent = 0.618`.
- One Cent is an independent visual event. It may appear with a Buy/Sell arrow or without either. Co-occurrence is not a requirement.

The arrow codes are provisional until confirmed against actual object properties. One Cent's exact object name/type/code is not yet known.

## Strategy Tester compatibility requirement
The user has confirmed that DARIC FIBO can be displayed with its chosen inputs in the Visual Strategy Tester and that its Fibonacci object and Buy/Sell arrows appear there. This confirms visual rendering, but does not yet prove that every transient object is visible to an independently running Inspector during the test.

The first validation run must therefore check, in the same tester visual chart:
1. Whether the Inspector can enumerate the DARIC FIBO objects through the normal chart-object API.
2. Whether `XIT_FIBO`, `UpArrow`, and `DownArrow` are returned with their expected names and properties.
3. Whether One Cent and any supporting objects are returned, including when no arrow is present.
4. Whether object changes and disappearance/reappearance are detected while the tester advances.
5. Whether the tester writes files to the expected MT4 tester/files location and timestamps remain useful for historical analysis.

Do not assume that visual appearance alone proves programmatic visibility. If an object is not returned by the chart-object enumeration API, record that limitation rather than guessing its values.

The Inspector must use one shared capture engine and one shared CSV schema in live/demo and tester modes. Any mode-specific behavior should be limited to file location, timestamp interpretation, and tester-safe scheduling. Do not fork the codebase.

## Design rules
1. Observe all chart objects, not only the three known names. This is necessary to discover the One Cent object's actual identity and any supporting objects.
2. Keep Buy arrows, Sell arrows, One Cent, and Fibonacci objects as independent event streams.
3. Give every observed object a stable identity within the observation session, based on chart, object name, type, and first-seen sequence. Do not merge separate objects merely because they occupy the same price or candle.
4. Record object creation, property changes, disappearance, and reappearance. A disappearance is an observation event; it is not assumed to mean the indicator intentionally deleted a signal.
5. Every event carries server/chart time, observation time, symbol, timeframe, object name, object type, anchor times/prices, color, arrow code where applicable, and a unique event sequence.
6. Record a complete Fibonacci snapshot whenever the Fibonacci object is created or any anchor/level changes. Preserve all level ratios and calculated prices together in the same snapshot.
7. Associate each arrow and One Cent observation with the Fibonacci snapshot that was current at that observation time. Never compare an old arrow with a later, moved Fibonacci object without preserving both versions.
8. Keep raw observations separate from derived analysis. The Inspector records facts; a later analysis layer calculates entry eligibility, target reach, excursion, and strategy performance.
9. No trading functions, order calls, indicator parameter changes, or chart-object modifications are permitted.
10. Do not rely exclusively on object names for classification. Preserve generic properties for every object; classify known objects conservatively and leave unknown objects as OTHER until verified.
11. Append records only. Never rewrite historical rows or overwrite earlier Fibonacci snapshots.
12. The scan interval must be configurable. Faster scans reduce, but cannot eliminate, the chance of missing an object that is created and deleted entirely between scans.

## CSV outputs

### 1) Fibo_ObjectEvents.csv
Append-only event log for every object:
- schema_version
- event_id
- observation_time
- chart_time
- symbol
- timeframe
- scan_sequence
- event_type: CREATE / CHANGE / DISAPPEAR / REAPPEAR
- object_name
- object_type
- object_class: BUY_ARROW / SELL_ARROW / FIBO / ONE_CENT / OTHER
- anchor1_time, anchor1_price
- anchor2_time, anchor2_price
- object_color
- arrow_code
- text_or_description
- visibility_timeframes
- signature

Object classification must remain conservative: known names/types can be classified; unknown objects remain OTHER until their identity is verified. One Cent is initially discovered through the all-object log and then explicitly mapped after its name/type/code/appearance behavior is confirmed.

### 2) Fibo_LevelSnapshots.csv
Append-only snapshots of every Fibonacci level:
- snapshot_id
- observation_time
- chart_time
- symbol
- timeframe
- fibo_object_name
- fibo_anchor1_time, fibo_anchor1_price
- fibo_anchor2_time, fibo_anchor2_price
- level_index
- level_ratio
- level_price
- trigger_ratio (configured value, initially 0.382)
- take_profit_ratio (configured value, initially 0.618)

Level prices are calculated from the exact anchor prices and each object's level ratio, and are also checked against MT4's object properties where supported. The raw anchor and ratio values must be retained so calculations can be reproduced.

### 3) Fibo_MarketContext.csv
Time-series context sampled independently of object events:
- observation_time
- bar_time
- symbol
- timeframe
- bid, ask, spread_points
- current_bar_open/high/low/close
- previous_closed_bar_time/open/high/low/close

Sampling interval will be configurable. The initial default should be modest to control file size; object changes must still be detected on every scan.

### 4) Fibo_SignalOutcomes.csv (later analysis stage, not required for first Inspector build)
One row per independent signal/event, with:
- signal_event_id
- signal_type (BUY_ARROW / SELL_ARROW / ONE_CENT)
- signal_time, signal_price
- associated_fibo_snapshot_id
- trigger_level_ratio/price
- take_profit_level_ratio/price
- relative_fibo_position
- max_favorable_excursion
- max_adverse_excursion
- first_level_reached
- target_reached
- elapsed_seconds / elapsed_bars

This file is generated by a later analysis process, not by guessing outcomes at signal time.

## Fibonacci and trading interpretation supplied by the user
- Trigger ratio: 0.382.
- Take-profit ratio: 0.618.
- A SELL arrow is considered for the sell-side setup when it appears above the Trigger location.
- A BUY arrow is considered for the buy-side setup when it appears below the Trigger location.
- The precise meaning of "above/below" must be evaluated against the current Fibonacci anchor orientation and actual level prices, not hard-coded as a simple ratio comparison.
- One Cent is an independent directional indication, especially at the outer Fibonacci extremes. It must be logged and evaluated whether or not an arrow appears at the same time.
- These are user-described strategy rules and must be validated against observed chart behavior before any automated trading implementation.

## First implementation boundary
Implement one MQL4 Inspector file in the existing `Fibo` folder, named `Fibo_Inspector.mq4`. Do not create a separate tester logger or a second version. The first implementation only observes and writes append-only CSV records. It must enumerate all chart objects and capture enough generic properties to identify the unknown One Cent object.

The Inspector must not:
- place, modify, or close trades;
- call trading functions;
- change DARIC FIBO inputs or internal state;
- create, move, rename, or delete chart objects;
- infer missing object values;
- treat an unverified object as One Cent.

For tester validation, attach/load DARIC FIBO and Inspector in the same Visual Strategy Tester chart context. If MT4's tester workflow requires the Inspector to run as an EA or custom indicator to access that chart context, choose the implementation form that can reliably enumerate the same chart objects. Keep the capture engine and CSV schema shared. Confirm file output path and timestamp behavior with a short test before running long historical ranges.

## Validation checklist
- Confirm XIT_FIBO and all its levels are captured.
- Confirm UpArrow and DownArrow are recorded independently, with exact time, price, color, and arrow code.
- Confirm all other objects are enumerated and One Cent can be identified without assuming its name.
- Confirm One Cent is captured even when no arrow exists.
- Confirm a moving Fibonacci object creates a new snapshot and never overwrites its earlier levels.
- Confirm timestamps are unambiguous and symbol/timeframe are included in every row.
- Confirm the same capture engine runs on a normal chart and the Visual Strategy Tester chart.
- Confirm tester output files are written to the expected tester/files location and can be retrieved.
- Confirm that an object created and removed between scans may be missed; document this limitation and tune scan frequency without claiming it can be eliminated.
- Compile in MetaEditor and inspect real CSV output before treating the tool as validated.
