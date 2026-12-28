/* Cortex-M4 processor replay. No motor I/O or interrupts. */
#include "stm32f446xx.h"
#include "speed_tick.h"
typedef struct { uint16_t count, target; } Sample;
static const Sample inputs[]={
#include "vectors.inc"
};
#define N (sizeof(inputs)/sizeof(inputs[0]))
typedef struct { float rpm, voltage; uint32_t pwm,cycles; } Record;
typedef struct { uint32_t done,n,hz,version; Record records[N]; } Output;
_Static_assert(sizeof(Output)==48224,"Check vector count and wire format");
static volatile Output *const results=(Output *)0x20008000u;
extern uint32_t _sbss, _ebss, _sdata, _edata, _sidata;
void Reset_Handler(void);
static void fault(void){ for(;;) __WFI(); }
__attribute__((section(".vectors"),used))
const uintptr_t table[16] = {0x20020000u,(uintptr_t)Reset_Handler,[2 ... 15]=(uintptr_t)fault};
void Reset_Handler(void){
    __disable_irq();
    SCB->CPACR |= (15u<<20);
    __DSB(); __ISB();
    for(uint32_t *p=&_sbss;p<&_ebss;p++) *p=0;
    uint32_t *src=&_sidata;
    for(uint32_t *p=&_sdata;p<&_edata;p++) *p=*src++;
    results->done=0;
    if ((RCC->CFGR & (RCC_CFGR_SWS | RCC_CFGR_HPRE))!=0) fault();
    CoreDebug->DEMCR |= CoreDebug_DEMCR_TRCENA_Msk;
    DWT->CYCCNT=0;DWT->CTRL |= DWT_CTRL_CYCCNTENA_Msk;
    for(unsigned j=0;j<N;j++){
        float y,u; unsigned short pwm;
        Sample s=inputs[j];
        uint32_t start=DWT->CYCCNT;
        speed_tick(s.count,(float)s.target,s.target>0 && s.target<=4000,&y,&u,&pwm);
        uint32_t elapsed=DWT->CYCCNT-start;
        results->records[j]=(Record){y,u,pwm,elapsed};
    }
    results->n=N;results->hz=16000000;results->version=1;
    __DMB();results->done=0x50494c31;__DSB();
    for(;;) __WFI();
}
