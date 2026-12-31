#include <gtest/gtest.h>
#include "fff.h"
#include "button.h"

DEFINE_FFF_GLOBALS;
FAKE_VALUE_FUNC(int, button_read);
FAKE_VOID_FUNC(button_notify);

class ButtonTest : public testing::Test {
protected:
    ButtonState state{};

    void SetUp() override
    {
        RESET_FAKE(button_read);
        RESET_FAKE(button_notify);
        FFF_RESET_HISTORY();
    }

    template <size_t N>
    void check(int (&inputs)[N], const char (&pressed)[N + 1],
               const char (&notifications)[N + 1])
    {
        ASSERT_EQ(0, state.pressed);
        SET_RETURN_SEQ(button_read, inputs, N);
        for (size_t i = 0; i < N; ++i) {
            SCOPED_TRACE(i + 1);
            button_step(&state);
            EXPECT_EQ(i + 1, button_read_fake.call_count);
            EXPECT_EQ(pressed[i] - '0', state.pressed);
            EXPECT_EQ(unsigned(notifications[i] - '0'), button_notify_fake.call_count);
        }
    }
};

TEST_F(ButtonTest, RejectsTwoOnSamples)
{
    int inputs[] = {1, 1, 0};
    check(inputs, "000", "000");
}

TEST_F(ButtonTest, RequiresThreeConsecutiveOnSamples)
{
    int inputs[] = {1, 0, 1, 0, 1, 1, 1};
    check(inputs, "0000001", "0000001");
}

TEST_F(ButtonTest, RearmsOnlyAfterThreeOffSamples)
{
    int inputs[] = {1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1};
    check(inputs, "001111" "11" "111" "110" "001",
                  "001111" "11" "111" "111" "112");
}
