#include "xparameters.h"
#include "xemacps.h"
#include "xil_printf.h"

int main(void)
{
    XEmacPs emac;
    XEmacPs_Config *cfg = XEmacPs_LookupConfig(XPAR_XEMACPS_0_BASEADDR);
    XEmacPs_CfgInitialize(&emac, cfg, cfg->BaseAddress);
    XEmacPs_SetMdioDivisor(&emac, MDC_DIV_224);

    u16 id1, id2, st;
    for (int a = 0; a < 32; a++) {
        XEmacPs_PhyRead(&emac, a, 2, &id1);
        XEmacPs_PhyRead(&emac, a, 3, &id2);
        if (id1 != 0xFFFF && id1 != 0x0000) {
            XEmacPs_PhyRead(&emac, a, 1, &st);
            xil_printf("PHY dir %d: ID1=%04X ID2=%04X status=%04X link=%d\r\n",
                       a, id1, id2, st, (st >> 2) & 1);
        }
    }
    xil_printf("scan terminado\r\n");
    while (1) {}
}