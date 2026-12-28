/* Build-only integration for the Stage 1 84 MHz timer clocks.
 * No external drive enable. TIM1 main output remains disabled.
 * The PIL image does not link this file. */
#include "stm32f446xx.h"
#include "speed_tick.h"

void hil_io_init_disarmed(void) {
    RCC->AHB1ENR |= RCC_AHB1ENR_GPIOAEN | RCC_AHB1ENR_GPIOBEN;
    RCC->APB1ENR |= RCC_APB1ENR_TIM4EN | RCC_APB1ENR_TIM6EN;
    RCC->APB2ENR |= RCC_APB2ENR_TIM1EN;
    (void)RCC->APB2ENR;
    TIM1->BDTR = 0;
    TIM1->CCER = 0;
    TIM1->PSC = 0; TIM1->ARR = 4199; TIM1->CCR1 = 0;
    TIM1->CCMR1 = (6u << 4) | TIM_CCMR1_OC1PE;
    TIM1->EGR = TIM_EGR_UG;
    GPIOA->AFR[1] = (GPIOA->AFR[1] & ~15u) | 1u;
    GPIOA->MODER = (GPIOA->MODER & ~(3u<<16)) | (2u<<16);
    GPIOB->AFR[0] = (GPIOB->AFR[0] & 0x00ffffffu) | 0x22000000u;
    GPIOB->MODER = (GPIOB->MODER & ~(15u<<12)) | (10u<<12);
    TIM4->CR1 = 0; TIM4->PSC = 0; TIM4->ARR = 65535;
    TIM4->CCER = 0; TIM4->CCMR1 = 0x0101u;
    TIM4->SMCR = 3; /* Encoder mode 3, both inputs */
    TIM4->CCER = TIM_CCER_CC1E | TIM_CCER_CC2E;
    TIM4->EGR = TIM_EGR_UG; TIM4->CNT = 0; TIM4->CR1 = TIM_CR1_CEN;
    TIM6->CR1 = 0; TIM6->PSC = 83; TIM6->ARR = 4999;
    TIM6->EGR = TIM_EGR_UG; TIM6->SR = 0; TIM6->CR1 = TIM_CR1_CEN;
}

/* Poll faster than 5 ms. Only a shadow command is computed. */
int hil_io_poll(float request, int enabled, float *rpm, float *voltage) {
    if (!(TIM6->SR & TIM_SR_UIF)) return 0;
    TIM6->SR = 0;
    unsigned short duty = 0;
    speed_tick((unsigned short)TIM4->CNT,request,enabled!=0,rpm,voltage,&duty);
    TIM1->CCR1 = duty;
    return 1;
}
