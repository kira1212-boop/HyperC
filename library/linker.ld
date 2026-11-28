OUTPUT_FORMAT("binary")
ENTRY(_start)

SECTIONS {
    . = 0x7C00;
    .boot : {
        *(.boot)
    }

    . = 0x7DFE;
    .bootsig : {
        SHORT(0xAA55)
    }

    . = 0x8000;
    .kernel : {
        *(.hcd_hdr)
        *(.text)
        *(.data)
    }
}
