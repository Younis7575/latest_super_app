<x-filament-panels::page>
    <x-filament::section>
        @if ($this->ready())
            Firebase is connected. Order updates, chat messages and driver offers are sent by themselves; use the button above for your own message.
        @else
            Firebase is not connected yet. Put the service account key in <code>storage/app/private/firebase.json</code> and reload this page.
        @endif
    </x-filament::section>
</x-filament-panels::page>
