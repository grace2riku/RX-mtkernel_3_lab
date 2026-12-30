#include <gtest/gtest.h>
#include "fff.h"
#include "led.h"

DEFINE_FFF_GLOBALS;
FAKE_VALUE_FUNC(int, led_write, int);

class LedTest : public testing::Test {
protected:
    LedState state{};

    void SetUp() override
    {
        RESET_FAKE(led_write);
        FFF_RESET_HISTORY();
    }
};

TEST_F(LedTest, TurnsOnThenOff)
{
    EXPECT_EQ(0, led_step(&state));
    EXPECT_EQ(1, state.on);
    ASSERT_EQ(1u, led_write_fake.call_count);
    EXPECT_EQ(1, led_write_fake.arg0_history[0]);

    EXPECT_EQ(0, led_step(&state));
    EXPECT_EQ(0, state.on);
    ASSERT_EQ(2u, led_write_fake.call_count);
    EXPECT_EQ(0, led_write_fake.arg0_history[1]);
}

TEST_F(LedTest, KeepsOffOnError)
{
    led_write_fake.return_val = -7;
    EXPECT_EQ(-8, led_step(&state));
    EXPECT_EQ(0, state.on);
    ASSERT_EQ(1u, led_write_fake.call_count);
    EXPECT_EQ(1, led_write_fake.arg0_history[0]);
}

TEST_F(LedTest, RetriesOnNextStep)
{
    int results[] = {-5, 0};
    SET_RETURN_SEQ(led_write, results, 2);

    EXPECT_EQ(-5, led_step(&state));
    EXPECT_EQ(0, state.on);
    ASSERT_EQ(1u, led_write_fake.call_count);
    EXPECT_EQ(1, led_write_fake.arg0_history[0]);

    EXPECT_EQ(0, led_step(&state));
    EXPECT_EQ(1, state.on);
    ASSERT_EQ(2u, led_write_fake.call_count);
    EXPECT_EQ(1, led_write_fake.arg0_history[1]);
}
