import QtQml

QtObject {
    id: auth

    required property QtObject backend
    required property string account
    required property list<string> session
    readonly property bool available: backend.available

    property bool active: false
    property bool waiting: false
    property bool echo: false
    property string prompt: ""
    property string status: ""
    property string pendingPassword: ""

    function submit(response: string): void {
        if (!available || !account)
            return;
        if (!active && response.length > 0) {
            pendingPassword = response;
            status = "";
            active = true;
            backend.createSession(account);
        } else if (waiting) {
            waiting = false;
            status = "";
            backend.respond(response);
        }
    }

    function fail(message: string): void {
        pendingPassword = "";
        waiting = false;
        active = false;
        status = message || "Não foi possível entrar.";
    }

    property Connections events: Connections {
        target: auth.backend

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) {
                auth.status = message;
                return;
            }

            // A senha inicial atende ao primeiro prompt secreto. Prompts
            // seguintes voltam a receber entrada pela tela.
            const password = auth.pendingPassword;
            auth.pendingPassword = "";
            if (!echoResponse && password !== "") {
                auth.backend.respond(password);
                return;
            }
            auth.prompt = message;
            auth.echo = echoResponse;
            auth.waiting = true;
        }

        function onAuthFailure(message) { auth.fail(message); }
        function onError(error) { auth.fail(error); }
        function onReadyToLaunch() {
            auth.pendingPassword = "";
            auth.backend.launch(auth.session, [], true);
        }
    }
}
