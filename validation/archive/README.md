# Development archive

I retain selected earlier definitions to make the evolution of the validation logic traceable. These files are not the current regression suite.

`queries/` contains definitions that differ from the latest saved model: earlier saved-model queries and standalone development versions where available. Identical copies are not repeated where identified. The superseded regression-style V16 is retained explicitly for traceability; use the revised V16 in the current query folder. The inventory records their origin and SHA-256 hash. Some archived definitions may use outdated measure names, references or calculation assumptions; they should not be executed against the final model as acceptance tests.

`delivery-baseline-history.csv` records the superseded and revised delivery-duration references. The population changed from 96,476 to 96,470 when six non-delivered orders with actual delivery timestamps were excluded. The mean was added as a separate assertion; its blank previous reference means no separate earlier assertion, not zero. These are documented reference values, not an original exported historical result table.

I do not have a complete archive of every historical query execution. The current checks are in [queries](../queries/).
