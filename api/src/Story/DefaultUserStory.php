<?php

namespace App\Story;

use App\Factory\EntityTypeFactory;
use App\Factory\User\GroupFactory;
use App\Factory\User\RoleFactory;
use App\Factory\User\UserFactory;
use League\Bundle\OAuth2ServerBundle\Manager\ClientManagerInterface;
use League\Bundle\OAuth2ServerBundle\Model\Client;
use League\Bundle\OAuth2ServerBundle\ValueObject\Grant;
use League\Bundle\OAuth2ServerBundle\ValueObject\Scope;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\PasswordHasher\PasswordHasherInterface;
use Symfony\Component\String\Slugger\AsciiSlugger;
use Zenstruck\Foundry\Attribute\AsFixture;
use Zenstruck\Foundry\Story;

#[AsFixture(name: 'default', groups: ['all'])]
final class DefaultUserStory extends Story
{
    public function build(): void
    {
        $slugger = new AsciiSlugger();
        self::addToPool('roles', RoleFactory::createSpecific());
        self::addToPool('entity_types', EntityTypeFactory::createSpecific());

        $groups = ['Administrateurs', 'Modérateurs'];
        foreach ($groups as $groupName) {
            $this->addToPool('groups', GroupFactory::createOne(['name' => $groupName, 'slug' => $slugger->slug($groupName)]));
        }

        $this->addState('superAdminGroup', GroupFactory::createOne(['name' => 'SuperAdmin', 'slug' => $slugger->slug('superadmin')]));
    }


}
