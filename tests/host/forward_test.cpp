#include <gtest/gtest.h>
#include "fff.h"
#include "forward.h"

DEFINE_FFF_GLOBALS;
FAKE_VOID_FUNC(write_value, int);

class ForwardTest : public testing::Test {
protected:
    void SetUp() override
    {
        RESET_FAKE(write_value);
        FFF_RESET_HISTORY();
    }
};

TEST_F(ForwardTest, WritesValueOnce)
{
    forward_value(42);
    EXPECT_EQ(1u, write_value_fake.call_count);
    EXPECT_EQ(42, write_value_fake.arg0_val);
}
