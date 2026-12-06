// Tests translate outside React with all of English, as the app does once
// it has loaded (the app starts with only ./core-messages).
import en from "@/messages/en";
import { setCurrentMessages } from "./messages";

setCurrentMessages("en", en);
