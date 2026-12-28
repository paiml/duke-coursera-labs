# the time of one prediction depends on the processor
s/one prediction: [0-9]* ms/one prediction: N ms/
# on some virtual machines the runtime cannot read the address of a PCI device and warns once while it loads: it depends
# on the machine, not on the model (only this warning is left out)
/\[W:onnxruntime:Default, device_discovery\.cc:[0-9]* GetPciBusId\] Skipping pci_bus_id for PCI path at /d
